# Altissimo - Google Cloud Folders (Terraform Module)

The repo contains a terraform module for creating Google Cloud folders under one parent (an organization or a folder) and managing each folder's IAM policy.

`altissimo-hq/terraform-google-folders`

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
| <a name="output_folders"></a> [folders](#output\_folders) | Folder Resources Map |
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
