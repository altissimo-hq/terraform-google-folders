locals {
  # Drop principals with no roles first, then drop folders left with no
  # principals, so a folder whose role lists are all empty gets no IAM policy
  # resource (and its IAM is left alone) instead of an empty authoritative one.
  folder_principals = {
    for folder, principals in var.folders : folder => {
      for principal, roles in principals : principal => roles
      if length(roles) > 0
    }
  }

  iam_policies = {
    for folder, principals in local.folder_principals : folder => principals
    if length(principals) > 0
  }
}
