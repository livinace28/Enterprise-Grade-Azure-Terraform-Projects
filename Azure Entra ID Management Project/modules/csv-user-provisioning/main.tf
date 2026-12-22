
locals {
  # Read and decode the CSV file
  csv_users = csvdecode(file(var.csv_file_path))

  # Convert CSV records into a map keyed by user_key
  users = {
    for user in local.csv_users : trimspace(user.user_key) => {
      user_principal_name = trimspace(user.user_principal_name)
      display_name        = trimspace(user.display_name)
      mail_nickname       = trimspace(user.mail_nickname)
      given_name          = trimspace(user.given_name)
      surname             = trimspace(user.surname)
      initial_password    = user.initial_password
    }
  }
}
