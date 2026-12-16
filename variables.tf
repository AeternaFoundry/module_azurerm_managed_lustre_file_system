variable "managed_lustre_file_systems" {
  description = <<EOT
Map of managed_lustre_file_systems, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku_name
    - storage_capacity_in_tb
    - subnet_id
    - zones
    - maintenance_window (block):
        - day_of_week (required)
        - time_of_day_in_utc (required)
Optional:
    - tags
    - encryption_key (block):
        - key_url (required)
        - source_vault_id (required)
    - hsm_setting (block):
        - container_id (required)
        - import_prefix (optional)
        - logging_container_id (required)
    - identity (block):
        - identity_ids (required)
        - type (required)
    - root_squash (block):
        - mode (required)
        - no_squash_nids (required)
        - squash_gid (optional)
        - squash_uid (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location               = string
    name                   = string
    resource_group_name    = string
    sku_name               = string
    storage_capacity_in_tb = number
    subnet_id              = string
    zones                  = set(string)
    tags                   = optional(map(string))
    maintenance_window = object({
      day_of_week        = string
      time_of_day_in_utc = string
    })
    encryption_key = optional(object({
      key_url         = string
      source_vault_id = string
    }))
    hsm_setting = optional(object({
      container_id         = string
      import_prefix        = optional(string)
      logging_container_id = string
    }))
    identity = optional(object({
      identity_ids = set(string)
      type         = string
    }))
    root_squash = optional(object({
      mode           = string
      no_squash_nids = string
      squash_gid     = optional(number)
      squash_uid     = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z_]{0,78}[0-9a-zA-Z]$", v.name))
      )
    ])
    error_message = "can contain alphanumeric characters, hyphens and underscores and start and end with alphanumeric and has to be between 2 and 80 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        contains(["Friday", "Monday", "Saturday", "Sunday", "Thursday", "Tuesday", "Wednesday"], v.maintenance_window.day_of_week)
      )
    ])
    error_message = "must be one of: \"Friday\", \"Monday\", \"Saturday\", \"Sunday\", \"Thursday\", \"Tuesday\", \"Wednesday\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        can(regex("^(0[0-9]|1[0-9]|2[0-3]|[0-9]):([0-5][0-9])$", v.maintenance_window.time_of_day_in_utc))
      )
    ])
    error_message = "must match the format HHmm where HH is 00-23 and mm is 00-59"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.root_squash == null || (contains(["All", "RootOnly"], v.root_squash.mode))
      )
    ])
    error_message = "must be one of: \"All\", \"RootOnly\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.root_squash == null || (v.root_squash.squash_gid == null || (v.root_squash.squash_gid >= 1))
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.root_squash == null || (v.root_squash.squash_uid == null || (v.root_squash.squash_uid >= 1))
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.storage_capacity_in_tb >= 4
      )
    ])
    error_message = "must be at least 4"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        can(regex("^(/[^/]+/[^/]+)+$", v.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        alltrue([for x in v.zones : length(x) > 0])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.hsm_setting == null || (can(regex("^(/[^/]+/[^/]+)+$", v.hsm_setting.container_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.hsm_setting == null || (can(regex("^(/[^/]+/[^/]+)+$", v.hsm_setting.logging_container_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.identity == null || (contains(["UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.identity == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.encryption_key == null || (can(regex("^(/[^/]+/[^/]+)+$", v.encryption_key.source_vault_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.managed_lustre_file_systems : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

