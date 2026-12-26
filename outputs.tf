output "folders" {
  description = "The google_folder resources, keyed by folder name (use .name for folders/<id> or .folder_id for the number)"
  value       = { for folder in keys(var.folders) : folder => google_folder.folders[folder] }
}
