using System;
using System.Collections.Generic;
using Newtonsoft.Json;
using Supabase.Postgrest.Attributes;
using Supabase.Postgrest.Models;

namespace OBergen.LiveResults
{
    /// <summary>
    /// Datamodell for live_results tabell i Supabase
    /// Matcher TypeScript interface LiveResult
    /// </summary>
    [Table("live_results")]
    public class LiveResult : BaseModel
    {
        [PrimaryKey("id", true)]
        [JsonProperty("id")]
        public string Id { get; set; } = string.Empty;

        [Column("competition_date")]
        [JsonProperty("competition_date")]
        public string CompetitionDate { get; set; } = string.Empty;

        [Column("eCard")]
        [JsonProperty("eCard")]
        public string Ecard { get; set; } = string.Empty;

        [Column("eCard2")]
        [JsonProperty("eCard2")]
        public string Ecard2 { get; set; } = string.Empty;

        [Column("firstName")]
        [JsonProperty("firstName")]
        public string FirstName { get; set; } = string.Empty;

        [Column("lastName")]
        [JsonProperty("lastName")]
        public string LastName { get; set; } = string.Empty;

        [Column("time")]
        [JsonProperty("time")]
        public string Time { get; set; } = string.Empty;

        [Column("status")]
        [JsonProperty("status")]
        public string Status { get; set; } = "A";

        [Column("statusMessage")]
        [JsonProperty("statusMessage")]
        public string StatusMessage { get; set; } = string.Empty;

        [Column("class")]
        [JsonProperty("class")]
        public string Class { get; set; } = string.Empty;

        [Column("course")]
        [JsonProperty("course")]
        public string Course { get; set; } = string.Empty;

        [Column("points")]
        [JsonProperty("points")]
        public string Points { get; set; } = "0";

        [Column("teamId")]
        [JsonProperty("teamId")]
        public string TeamId { get; set; } = string.Empty;

        [Column("teamName")]
        [JsonProperty("teamName")]
        public string TeamName { get; set; } = string.Empty;

        [Column("splitTimes")]
        [JsonProperty("splitTimes")]
        public List<SplitTime>? SplitTimes { get; set; }

        [Column("finished_at")]
        [JsonProperty("finished_at")]
        public DateTime FinishedAt { get; set; } = DateTime.UtcNow;

        [Column("created_at")]
        [JsonProperty("created_at", NullValueHandling = NullValueHandling.Ignore)]
        public DateTime? CreatedAt { get; set; }

        [Column("updated_at")]
        [JsonProperty("updated_at", NullValueHandling = NullValueHandling.Ignore)]
        public DateTime? UpdatedAt { get; set; }
    }

    /// <summary>
    /// Strekktid for en enkelt post
    /// </summary>
    public class SplitTime
    {
        [JsonProperty("number")]
        public int Number { get; set; }

        [JsonProperty("code")]
        public string Code { get; set; } = string.Empty;

        [JsonProperty("splittime")]
        public int Splittime { get; set; }

        [JsonProperty("totaltime")]
        public int Totaltime { get; set; }
    }
}
