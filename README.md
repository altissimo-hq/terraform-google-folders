# Altissimo - Google Cloud Folders (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-folders/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-folders/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Ffolders%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/folders/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Ffolders%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/folders/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-folders/blob/main/versions.tf)
[![Google Provider >=6.0](https://img.shields.io/badge/google-%3E%3D6.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-folders)](https://github.com/altissimo-hq/terraform-google-folders/blob/main/LICENSE)

A Terraform module that creates Google Cloud folders under one parent (an organization or a folder) and manages each folder's IAM policy.

Published on the Terraform Registry as [`altissimo-hq/folders/google`](https://registry.terraform.io/modules/altissimo-hq/folders/google).

## Usage

```hcl
module "folders" {
  source  = "altissimo-hq/folders/google"
  version = "~> 1.1"

  parent = "organizations/123456789"

  folders = {
    "Production" = {
      "group:prod-admins@example.com" = ["roles/resourcemanager.folderAdmin"]
    }
    "Sandbox" = {} # no policy: the folder's IAM is left alone
  }
}
```

## Things to know

* **Each folder's IAM policy is authoritative.** When a folder has at least one principal with at least one role, `google_folder_iam_policy` replaces every role on that folder with exactly those bindings.
* **A folder with no roles is left alone.** If a folder's map is empty, or every principal in it has an empty role list, the module creates no IAM policy for it and doesn't touch its IAM (fixed in 1.1.1; before that, empty role lists set an empty policy).
* **Removing a folder's last role empties its IAM policy.** The "left alone" rule above applies to a folder that never had roles. If a folder *had* roles and you change it to `{}` (or empty every role list), the plan destroys its `google_folder_iam_policy`, and destroying that resource sets an empty IAM policy on the folder, removing every binding, including any added outside Terraform. To stop managing the policy and keep the live bindings, remove it from state before you apply:

  ```sh
  terraform state rm 'module.<name>.google_folder_iam_policy.folders["<folder>"]'
  ```

* **The key is the folder's display name.** Renaming a key plans to destroy the folder and create a new one, which `deletion_protection` blocks. To rename a folder in place, move it in state along with the key change; the plan then shows an in-place `display_name` update:

  ```hcl
  moved {
    from = module.folders.google_folder.folders["Old name"]
    to   = module.folders.google_folder.folders["New name"]
  }
  ```

  If the folder has an IAM policy, add a second `moved` block for `google_folder_iam_policy.folders` with the same keys. Without it, the old key's policy is destroyed, which empties the folder's IAM, as above.

* **One level per call.** The module creates folders under a single `parent`. For subfolders, call it again with a folder from the first call as the parent:

  ```hcl
  module "subfolders" {
    source  = "altissimo-hq/folders/google"
    version = "~> 1.1"

    parent  = module.folders.folders["Production"].name
    folders = { "Apps" = {} }
  }
  ```

* **`deletion_protection`** defaults to `true`, so destroying a folder needs it set to `false` and applied first.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_folder.folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder) | resource |
| [google_folder_iam_policy.folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_policy) | resource |
| [google_iam_policy.folders](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/iam_policy) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Prevent Terraform from destroying the folders. Passed through to google\_folder.deletion\_protection (defaults to true since google provider 6.0.0). | `bool` | `true` | no |
| <a name="input_folders"></a> [folders](#input\_folders) | Map of folder names => principals => roles. | `map(map(list(string)))` | n/a | yes |
| <a name="input_parent"></a> [parent](#input\_parent) | Parent Name (ex. organizations/123456789 or folders/123456789) | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_folders"></a> [folders](#output\_folders) | The google\_folder resources, keyed by folder name (use .name for folders/<id> or .folder\_id for the number) |
<!-- END_TF_DOCS -->

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).
