using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Supabase;

namespace OBergen.LiveResults
{
    /// <summary>
    /// Service for å laste opp live resultater til Supabase
    /// Overvåker results.json og oppdaterer database automatisk
    /// </summary>
    public class LiveResultsService
    {
        private Client? _supabase;
        private IConfiguration _config;
        private string _competitionDate = string.Empty;
        private string _metadataPath;
        private string _resultsJsonPath;
        private int _watchInterval;
        private FileSystemWatcher? _fileWatcher;
        private DateTime _lastProcessedTime = DateTime.MinValue;

        public LiveResultsService()
        {
            // Last konfigurasjon fra appsettings.json
            _config = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json", optional: false)
                .Build();

            _metadataPath = _config["EmitExport:MetadataPath"] ?? "metadata.json";
            _resultsJsonPath = _config["EmitExport:ResultsPath"] ?? "results.json";
            _watchInterval = int.Parse(_config["EmitExport:IntervalSeconds"] ?? "60") * 1000;
        }

        /// <summary>
        /// Initialiser tilkobling til Supabase
        /// </summary>
        public async Task InitializeAsync()
        {
            var url = _config["Supabase:Url"];
            var serviceRoleKey = _config["Supabase:ServiceRoleKey"];

            if (string.IsNullOrEmpty(url) || string.IsNullOrEmpty(serviceRoleKey))
            {
                throw new InvalidOperationException(
                    "Supabase URL og Service Role Key må være satt i appsettings.json"
                );
            }

            var options = new SupabaseOptions
            {
                AutoRefreshToken = true,
                AutoConnectRealtime = false // Vi trenger ikke realtime på server-siden
            };

            _supabase = new Client(url, serviceRoleKey, options);
            await _supabase.InitializeAsync();

            Console.WriteLine($"✅ Tilkoblet Supabase: {_competitionDate}");
        }

        /// <summary>
        /// Last opp konkurransemetadata fra metadata.json til live_competitions
        /// </summary>
        public async Task UploadMetadataAsync()
        {
            if (_supabase == null)
                throw new InvalidOperationException("Supabase ikke initialisert. Kall InitializeAsync() først.");

            if (!File.Exists(_metadataPath))
            {
                Console.WriteLine($"⚠️ Finner ikke {_metadataPath}");
                return;
            }

            try
            {
                var json = await File.ReadAllTextAsync(_metadataPath);
                var metadata = JsonConvert.DeserializeObject<EmitMetadata>(json);

                if (metadata == null)
                {
                    Console.WriteLine("⚠️ Kunne ikke lese metadata.json");
                    return;
                }

                if (string.IsNullOrEmpty(metadata.Date))
                {
                    Console.WriteLine("⚠️ metadata.json mangler 'date'-felt");
                    return;
                }

                _competitionDate = metadata.Date;

                var competition = new LiveCompetition
                {
                    CompetitionDate = _competitionDate,
                    Name = metadata.Name,
                    Date = metadata.Date,
                    Location = metadata.Location,
                    Organizer = metadata.Organizer,
                    EventType = metadata.EventType,
                    TerrainType = metadata.TerrainType,
                    Courses = metadata.Courses ?? new List<Course>(),
                    Status = "live"
                };

                var response = await _supabase
                    .From<LiveCompetition>()
                    .OnConflict("competition_date")
                    .Upsert(competition);

                if (response.Models.Count > 0)
                    Console.WriteLine($"✅ Metadata: {competition.Name} ({_competitionDate})");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Feil ved upload av metadata: {ex.Message}");
            }
        }

        /// <summary>
        /// Last opp et enkelt resultat (INSERT eller UPDATE)
        /// </summary>
        public async Task<LiveResult?> UpsertResultAsync(EmitResult emitResult)
        {
            if (_supabase == null)
            {
                throw new InvalidOperationException("Supabase ikke initialisert. Kall InitializeAsync() først.");
            }

            var liveResult = MapToLiveResult(emitResult);

            try
            {
                // Upsert: oppdaterer hvis finnes, oppretter hvis ikke
                var response = await _supabase
                    .From<LiveResult>()
                    .Upsert(liveResult);

                if (response.Models.Count > 0)
                {
                    var uploaded = response.Models[0];
                    Console.WriteLine(
                        $"✅ {uploaded.FirstName} {uploaded.LastName} ({uploaded.Class}) - " +
                        $"{(!string.IsNullOrEmpty(uploaded.Time) ? uploaded.Time : uploaded.Status)}"
                    );
                    return uploaded;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Feil ved upload: {ex.Message}");
            }

            return null;
        }

        /// <summary>
        /// Last opp flere resultater i batch (effektivt)
        /// </summary>
        public async Task<int> BatchUpsertResultsAsync(List<EmitResult> emitResults)
        {
            if (_supabase == null)
            {
                throw new InvalidOperationException("Supabase ikke initialisert. Kall InitializeAsync() først.");
            }

            var liveResults = emitResults.Select(MapToLiveResult).ToList();
            int successCount = 0;

            try
            {
                var response = await _supabase
                    .From<LiveResult>()
                    .OnConflict("competition_date,eCard")
                    .Upsert(liveResults);

                successCount = response.Models.Count;
                Console.WriteLine($"✅ Lastet opp {successCount} av {emitResults.Count} resultater");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Feil ved batch upload: {ex.Message}");
            }

            return successCount;
        }

        /// <summary>
        /// Last opp metadata og alle resultater
        /// </summary>
        public async Task UploadAllResultsAsync()
        {
            await UploadMetadataAsync();

            if (!File.Exists(_resultsJsonPath))
            {
                Console.WriteLine($"⚠️ Finner ikke {_resultsJsonPath}");
                return;
            }

            try
            {
                var json = await File.ReadAllTextAsync(_resultsJsonPath);
                var emitResults = JsonConvert.DeserializeObject<List<EmitResult>>(json);

                if (emitResults == null || emitResults.Count == 0)
                {
                    Console.WriteLine("⚠️ Ingen resultater funnet i JSON-filen");
                    return;
                }

                Console.WriteLine($"📁 Leste {emitResults.Count} resultater fra {_resultsJsonPath}");
                await BatchUpsertResultsAsync(emitResults);
                _lastProcessedTime = DateTime.Now;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Feil ved lesing av results.json: {ex.Message}");
            }
        }

        /// <summary>
        /// Start kontinuerlig overvåking av results.json
        /// </summary>
        public async Task StartWatchingResultsFileAsync()
        {
            Console.WriteLine($"👀 Overvåker {_metadataPath} og {_resultsJsonPath}...");
            Console.WriteLine($"🔄 Sjekker hver {_watchInterval / 1000} sekund");

            // Initial upload
            await UploadAllResultsAsync();

            // Timer-basert polling (mer robust enn FileSystemWatcher)
            var timer = new System.Timers.Timer(_watchInterval);
            timer.Elapsed += async (sender, e) =>
            {
                var metadataChanged = File.Exists(_metadataPath) && File.GetLastWriteTime(_metadataPath) > _lastProcessedTime;
                var resultsChanged = File.Exists(_resultsJsonPath) && File.GetLastWriteTime(_resultsJsonPath) > _lastProcessedTime;

                if (metadataChanged || resultsChanged)
                {
                    var trigger = metadataChanged ? Path.GetFileName(_metadataPath) : Path.GetFileName(_resultsJsonPath);
                    Console.WriteLine($"🔔 Fil oppdatert: {trigger} ({DateTime.Now:HH:mm:ss})");
                    await UploadAllResultsAsync();
                }
            };
            timer.Start();

            // Kjør kontinuerlig
            await Task.Delay(Timeout.Infinite);
        }

        /// <summary>
        /// Konverter fra Emit-format til Supabase LiveResult-format
        /// </summary>
        private LiveResult MapToLiveResult(EmitResult emit)
        {
            return new LiveResult
            {
                Id = emit.Id,
                CompetitionDate = _competitionDate,
                Ecard = emit.ECard,
                Ecard2 = emit.ECard2,
                FirstName = emit.FirstName,
                LastName = emit.LastName,
                Class = emit.Class,
                Course = emit.Course,
                Time = emit.Time,
                Status = emit.Status,
                StatusMessage = emit.StatusMessage,
                Points = emit.Points,
                TeamId = emit.TeamId,
                TeamName = emit.TeamName,
                SplitTimes = emit.SplitTimes?.Select(st => new SplitTime
                {
                    Number = st.Number,
                    Code = st.Code,
                    Splittime = st.Splittime,
                    Totaltime = st.Totaltime
                }).ToList(),
                FinishedAt = DateTime.UtcNow
            };
        }
    }
}
