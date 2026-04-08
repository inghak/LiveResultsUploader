using System;
using System.Collections.Generic;
using Newtonsoft.Json;

namespace OBergen.LiveResults
{
    /// <summary>
    /// Datamodell for results.json fra ET2002/Emit-systemet
    /// Tilpasset det eksisterende formatet du allerede genererer
    /// </summary>
    public class EmitResult
    {
        [JsonProperty("id")]
        public string Id { get; set; } = string.Empty;

        [JsonProperty("eCard")]
        public string ECard { get; set; } = string.Empty;

        [JsonProperty("eCard2")]
        public string ECard2 { get; set; } = string.Empty;

        [JsonProperty("firstName")]
        public string FirstName { get; set; } = string.Empty;

        [JsonProperty("lastName")]
        public string LastName { get; set; } = string.Empty;

        [JsonProperty("time")]
        public string Time { get; set; } = string.Empty;

        [JsonProperty("status")]
        public string Status { get; set; } = "A";

        [JsonProperty("statusMessage")]
        public string StatusMessage { get; set; } = string.Empty;

        [JsonProperty("class")]
        public string Class { get; set; } = string.Empty;

        [JsonProperty("course")]
        public string Course { get; set; } = string.Empty;

        [JsonProperty("points")]
        public string Points { get; set; } = "0";

        [JsonProperty("teamId")]
        public string TeamId { get; set; } = string.Empty;

        [JsonProperty("teamName")]
        public string TeamName { get; set; } = string.Empty;

        [JsonProperty("splitTimes")]
        public List<EmitSplitTime>? SplitTimes { get; set; }
    }

    public class EmitSplitTime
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
