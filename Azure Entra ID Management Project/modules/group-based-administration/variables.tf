variable "csv_file_path" {
  description = "Path to the CSV file containing group administration details"
  type        = string

  validation {
    condition     = length(trimspace(var.csv_file_path)) > 0
    error_message = "The group CSV file path cannot be empty."
  }
}
