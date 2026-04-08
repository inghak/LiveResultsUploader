using System;
using System.Collections.Generic;
using Newtonsoft.Json;
using Supabase.Postgrest.Attributes;
using Supabase.Postgrest.Models;

namespace OBergen.LiveResults
{
    /// <summary>
    /// Live competition metadata model matching Supabase live_competitions table
    /// </summary>
    [Table("live_competitions")]
    public class LiveCompetition : BaseModel
    {
        [PrimaryKey("id", false)]
        [JsonProperty("id", NullValueHandling = NullValueHandling.Ignore)]
        public string? Id { get; set; }

        [Column("competition_date")]
        [JsonProperty("competition_date")]
        public string CompetitionDate { get; set; } = string.Empty;

        [Column("name")]
        [JsonProperty("name")]
        public string Name { get; set; } = string.Empty;

        [Column("date")]
        [JsonProperty("date")]
        public string Date { get; set; } = string.Empty;

        [Column("organizer")]
        [JsonProperty("organizer")]
        public string Organizer { get; set; } = string.Empty;

        [Column("location")]
        [JsonProperty("location")]
        public string Location { get; set; } = string.Empty;

        [Column("courses")]
        [JsonProperty("courses")]
        public List<Course> Courses { get; set; } = new List<Course>();

        [Column("eventType")]
        [JsonProperty("eventType")]
        public string EventType { get; set; } = "Normal";

        [Column("terrainType")]
        [JsonProperty("terrainType")]
        public string TerrainType { get; set; } = "Skog";

        [Column("status")]
        [JsonProperty("status")]
        public string Status { get; set; } = "live";

        [Column("created_at")]
        [JsonProperty("created_at", NullValueHandling = NullValueHandling.Ignore)]
        public DateTime? CreatedAt { get; set; }

        [Column("updated_at")]
        [JsonProperty("updated_at", NullValueHandling = NullValueHandling.Ignore)]
        public DateTime? UpdatedAt { get; set; }
    }

    public class Course
    {
        [JsonProperty("name")]
        public string Name { get; set; } = string.Empty;

        [JsonProperty("length")]
        public int Length { get; set; }

        [JsonProperty("level")]
        public string Level { get; set; } = string.Empty;

        [JsonProperty("controls")]
        public List<Control> Controls { get; set; } = new List<Control>();
    }

    public class Control
    {
        [JsonProperty("no")]
        public int No { get; set; }

        [JsonProperty("code")]
        public string Code { get; set; } = string.Empty;
    }

    public class EmitMetadata
    {
        [JsonProperty("date")]
        public string? Date { get; set; }

        [JsonProperty("name")]
        public string Name { get; set; } = string.Empty;

        [JsonProperty("organizer")]
        public string Organizer { get; set; } = string.Empty;

        [JsonProperty("location")]
        public string Location { get; set; } = string.Empty;

        [JsonProperty("eventType")]
        public string EventType { get; set; } = "Normal";

        [JsonProperty("terrainType")]
        public string TerrainType { get; set; } = "Skog";

        [JsonProperty("courses")]
        public List<Course>? Courses { get; set; }
    }
}
