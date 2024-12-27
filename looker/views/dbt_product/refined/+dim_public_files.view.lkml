include: "/looker/views/dbt_product/base/dim_public_files.view.lkml"
view: +dim_public_files {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      file_id,
      created_date,
      process_type,
      original_file_name
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: organizations_with_uploaded_msa {
    type: count_distinct
    label: "Distinct count Orgs with uploaded GP MSA"
    sql: case when ${public_file_key} like '%_msa.pdf%' then ${organization_id} end ;;
    description: "Count the organizations with uploaded GP MSA"
    drill_fields: [detail*]
  }

  measure: total_organizations_with_files {
    type: count_distinct
    sql: ${organization_id};;
    description: "Count the number of organizations that have uploaded a file"
    drill_fields: [detail*]
  }

  measure: organizations_with_uploaded_msa_ratio {
    type: number
    value_format: "0.00%"
    label: "Orgs with Uploaded GP MSA on Total Active GP Orgs - Ratio %"
    sql: ${organizations_with_uploaded_msa} / ${fact_gp_employments_activity.count_active_organizations} ;;
    description: "Organizations with uploaded GP MSA over total Active GP Orgs - ratio"
    drill_fields: [detail*]
  }

  measure: organizations_with_secure_vault_files {
    type: count_distinct
    label: "Distinct count Orgs with Secure Vault Files"
    sql: ${organization_id} ;;
    description: "Count the organizations with at least one file uploaded to the secure vault"
    filters: [process_type: "secure_vault_files"]
    drill_fields: [detail*]
  }

  measure: organizations_with_profile_secure_vault_files {
    type: count_distinct
    label: "Distinct count Orgs with Worker Secure Vault Files"
    sql: ${organization_id};;
    description: "Count the organizations with at least one file uploaded to the profile secure vault"
    filters: [process_type: "hris_secure_vault_files"]
    drill_fields: [detail*]
  }

  measure: uploaders_with_profile_secure_vault_files {
    type: count_distinct
    label: "Distinct count Profiles with Worker Secure Vault Files"
    sql: ${uploader_id};;
    description: "Count the organizations with at least one file uploaded to the profile secure vault"
    filters: [process_type: "hris_secure_vault_files"]
    drill_fields: [detail*]
  }

  measure: total_secure_vault_files {
    type: count_distinct
    sql: ${file_id} ;;
    description: "Count the number of files that have been uploaded to the secure vault"
    filters: [process_type: "secure_vault_files"]
    drill_fields: [detail*]
  }

  measure: total_profile_secure_vault_files {
    type: count_distinct
    sql: ${file_id} ;;
    description: "Count the number of files that have been uploaded to the secure vault by workers"
    filters: [process_type: "hris_secure_vault_files"]
    drill_fields: [detail*]
  }

}
