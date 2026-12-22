
output "created_groups" {
  description = "Entra ID security groups managed by Terraform"

  value = module.groups.group_details
}


output "group_memberships" {
  description = "User-to-group membership relationships managed by Terraform"

  value = module.group_membership.membership_details
}

output "applications" {
  description = "Microsoft Entra ID App Registrations managed by Terraform"
  value       = module.applications.application_details
}

output "service_principals" {
  description = "Microsoft Entra ID Service Principals managed by Terraform"
  value       = module.service_principals.service_principal_details
}

output "app_role_assignments" {
  description = "Application role assignments managed by Terraform"

  value = module.app_role_assignments.app_role_assignment_details
}

output "lifecycle_managed_users" {
  description = "User lifecycle status managed by Terraform"

  value = {
    for user_key, user in module.lifecycle_management.lifecycle_managed_users :
    user_key => {
      user_principal_name = user.user_principal_name
      account_enabled     = user.account_enabled
    }
  }
}
