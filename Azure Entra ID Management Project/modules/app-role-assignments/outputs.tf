output "app_role_assignment_details" {
  description = "Details of assigned application roles"

  value = {
    for assignment_key, assignment in azuread_app_role_assignment.this :
    assignment_key => {
      id                  = assignment.id
      app_role_id         = assignment.app_role_id
      principal_object_id = assignment.principal_object_id
      resource_object_id  = assignment.resource_object_id
    }
  }
}
