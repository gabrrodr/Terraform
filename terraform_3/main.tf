resource "local_file" "first" {
  content  = "I am the first local file"
  filename = "${path.module}/local_file_first.txt"

  lifecycle {
    prevent_destroy = true
  }
}

resource "local_file" "second" {
  content  = "I am the second local file"
  filename = "${path.module}/local_file_second.txt"

  depends_on = [local_file.first]
}

resource "local_file" "imported" {
  filename = "${path.module}/imported.txt"
  content  = "I already exist"
}