locals {
  csv_groups = csvdecode(file(var.csv_file_path))

  groups = {
    for group in local.csv_groups :
    trimspace(group.group_key) => {
      display_name     = trimspace(group.display_name)
      description      = trimspace(group.description)
      security_enabled = tobool(trimspace(group.security_enabled))
      mail_enabled     = tobool(trimspace(group.mail_enabled))
      mail_nickname    = trimspace(group.mail_nickname)
    }
  }
}
