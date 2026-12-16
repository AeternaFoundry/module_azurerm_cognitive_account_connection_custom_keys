variable "cognitive_account_connection_custom_keys" {
  description = <<EOT
Map of cognitive_account_connection_custom_keys, attributes below
Required:
    - category
    - cognitive_account_id
    - custom_keys (or both of the two fields below)
    - custom_keys_key_vault_id (with custom_keys_key_vault_secret_name, reads custom_keys from Key Vault instead)
    - custom_keys_key_vault_secret_name (with custom_keys_key_vault_id, reads custom_keys from Key Vault instead)
    - name
    - target
Optional:
    - metadata
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    category                          = string
    cognitive_account_id              = string
    custom_keys                       = optional(map(string))
    custom_keys_key_vault_id          = optional(string)
    custom_keys_key_vault_secret_name = optional(string)
    name                              = string
    target                            = string
    metadata                          = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_custom_keys : (
        v.custom_keys != null || (v.custom_keys_key_vault_id != null && v.custom_keys_key_vault_secret_name != null)
      )
    ])
    error_message = "must set custom_keys, or both custom_keys_key_vault_id and custom_keys_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_custom_keys : (
        (v.custom_keys_key_vault_id == null) == (v.custom_keys_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both custom_keys_key_vault_id and custom_keys_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_custom_keys : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9_-]{2,32}$", v.name))
      )
    ])
    error_message = "`name` must be between 3 and 33 characters long, start with an alphanumeric character, and contain only alphanumeric characters, dashes(-) or underscores(_)."
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_custom_keys : (
        contains(["CustomKeys", "RemoteA2A", "RemoteTool"], v.category)
      )
    ])
    error_message = "must be one of: \"CustomKeys\", \"RemoteA2A\", \"RemoteTool\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_custom_keys : (
        length(v.target) > 0
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

