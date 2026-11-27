output "first_file_path" {
  description = "Path of the local_file_first"
  value       = local_file.first.filename
}

output "second_file_path" {
  description = "Path of the local_file_second"
  value       = local_file.second.filename
}