locals {
  # Read user profile attributes from CSV
  user_attribute_records = csvdecode(
    file("${path.root}/../../data/user-attributes.csv")
  )

  user_attributes = {
    for record in local.user_attribute_records :
    trimspace(record.user_key) => {
      department     = trimspace(record.department)
      job_title      = trimspace(record.job_title)
      usage_location = trimspace(record.usage_location)
    }
  }

  # Read user-to-group membership relationships
  membership_records = csvdecode(
    file("${path.root}/../../data/group-membership.csv")
  )

  memberships = {
    for membership in local.membership_records :
    trimspace(membership.membership_key) => {
      user_key  = trimspace(membership.user_key)
      group_key = trimspace(membership.group_key)
    }
  }

  user_object_ids = {
    for user_key, user in module.users.user_details :
    user_key => user.object_id
  }

  group_object_ids = {
    for group_key, group in module.groups.group_details :
    group_key => group.object_id
  }
}

# Module 2: CSV user provisioning
module "csv_user_provisioning" {
  source        = "../../modules/csv-user-provisioning"
  csv_file_path = "${path.root}/../../data/users.csv"
}

# Module 5: User attributes enrichment
module "user_attributes" {
  source = "../../modules/user-attributes"

  users           = module.csv_user_provisioning.users
  user_attributes = local.user_attributes
}

module "lifecycle_management" {
  source = "../../modules/lifecycle-management"

  users             = module.user_attributes.enriched_users
  lifecycle_actions = var.lifecycle_actions
}

# Module 1: Entra ID user management
module "users" {
  source = "../../modules/users"

  users = module.lifecycle_management.lifecycle_managed_users
}

# Module 3: Entra ID group management
module "groups" {
  source = "../../modules/groups"

  groups = module.group_based_administration.groups
}

# Module 4: Group membership management
module "group_membership" {
  source = "../../modules/group-membership"

  users       = local.user_object_ids
  groups      = local.group_object_ids
  memberships = local.memberships
}

# Module 6: CSV-based group administration
module "group_based_administration" {
  source = "../../modules/group-based-administration"

  csv_file_path = "${path.root}/../../data/groups.csv"
}

# Module 7: Microsoft Entra ID App Registrations
module "applications" {
  source = "../../modules/applications"

  applications = var.applications
}

# Module 8: Microsoft Entra ID Service Principals
module "service_principals" {
  source = "../../modules/service-principals"

  service_principals = {
    for sp_key, sp in var.service_principals :
    sp_key => merge(sp, {
      client_id = module.applications.application_details[sp_key].client_id
    })
  }
}

module "app_role_assignments" {
  source = "../../modules/app-role-assignments"

  client_service_principals = {
    reports_client_dev = module.service_principals.service_principal_details["reports_client_dev"].object_id
  }

  resource_service_principals = {
    entra_terraform_dev = module.service_principals.service_principal_details["entra_terraform_dev"].object_id
  }

  assignments = {
    reports_read_assignment = {
      client_key   = "reports_client_dev"
      resource_key = "entra_terraform_dev"

      app_role_id = one([
        for role in module.applications.application_details["entra_terraform_dev"].app_roles :
        role.id if role.value == "Reports.Read"
      ])
    }
  }
}
