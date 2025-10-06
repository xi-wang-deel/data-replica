view: payroll_packages {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.payroll_packages
    -- if prod -- analytics.payroll.payroll_packages
    ;;

##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

  set: detail_payroll {
    fields: [
      legal_entity_id,
      experience_type,
      package_type,
      description
    ]
  }

##################
#---DIMENSIONS---#
##################

  dimension: payroll_package_id {
    primary_key: yes
    label: "Payroll Package ID"
    group_label: "IDs"
    type: string
    description: "The ID of the payroll package. It is the table Primary Key "
    sql: ${TABLE}."PAYROLL_PACKAGE_ID" ;;
  }

  dimension: payroll_settings_id {
    hidden: yes
    label: "Payroll Settings ID"
    group_label: "IDs"
    type: string
    description: "The ID of the payroll setting. It is a FK to payroll settings model"
    sql: ${TABLE}."PAYROLL_SETTINGS_ID" ;;
  }

  dimension: legal_entity_id {
    label: "Entity ID"
    group_label: "IDs"
    type: string
    description: "The ID of entity related to the payroll package"
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: payroll_event_external_id {
    label: "Payroll Event ID"
    group_label: "IDs"
    type: string
    description: "The ID of the payroll event. It is a FK to payroll events models"
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_ID" ;;
  }

  dimension: icp_id {
    label: "ICP ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: uploader_id {
    label: "Package Uploader ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."UPLOADER_ID" ;;
  }

  dimension: global_general_ledger_report_template_id {
    label: "GP GL Template ID"
    group_label: "IDs"
    type: string
    description: "The template ID used in the Global Payroll General Ledger report"
    sql: ${TABLE}."GP_GL_TEMPLATE_ID" ;;
  }

  dimension: customer_deliverable_id {
    label: "Customer Deliverable ID"
    group_label: "IDs"
    type: string
    description: "ID to identify customer deliverable documents uploaded"
    sql: ${TABLE}."CUSTOMER_DELIVERABLE_ID" ;;
  }


  dimension_group: created {
    group_label: "Date Fields"
    type: time
    timeframes: [raw,date,week,month,quarter,year]
    description: "The creation date of the the payroll package"
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: uploaded {
    group_label: "Date Fields"
    type: time
    timeframes: [raw,date,week,month,quarter,year]
    description: "The uploaded date of the the payroll package"
    sql: ${TABLE}."UPLOADED_AT" ;;
  }

  dimension_group: updated {
    group_label: "Date Fields"
    type: time
    timeframes: [raw,date,week,month,quarter,year]
    description: "The update date of the the payroll package"
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: published {
    group_label: "Date Fields"
    type: time
    timeframes: [raw,date,week,month,quarter,year]
    description: "The published date of the the payroll package when it is published"
    sql: ${TABLE}."PUBLISHED_AT" ;;
  }

  dimension_group: work_cycle_start {
    group_label: "Date Fields"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."WORK_CYCLE_START_DATE" ;;
  }

  dimension_group: work_cycle_end {
    group_label: "Date Fields"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."WORK_CYCLE_END_DATE" ;;
  }

  dimension_group: first_payroll_submitted_at {
    group_label: "Date Fields"
    description: "Identify when the packages`s payroll was SUBMITTED by the first time. Submitted payroll means a payroll with action = SUBMIT_REPORT"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT" ;;
  }

  dimension_group: first_payroll_published_at {
    group_label: "Date Fields"
    description: "Identify when the packages`s payroll was PUBLISHED by the first time. Published payroll means a payroll with action = APPROVE"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."FIRST_PAYROLL_PUBLISHED_AT" ;;
  }

  dimension_group: first_payroll_prm_uploaded_at {
    group_label: "Date Fields"
    description: "Identify when the packages`s payroll was uploaded by PRM. PRM uploaded payroll means a payroll with action = PUBLISH"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."FIRST_PAYROLL_PRM_UPLOADED_AT" ;;
  }

  dimension_group: first_payroll_approved_at {
    group_label: "Date Fields"
    description: "Identify when the packages`s payroll was APPROVED by the client. Approved payroll means a payroll with action is SELF_PAYMENT or DEEL_PAYMENT"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}."FIRST_PAYROLL_APPROVED_AT" ;;
  }

  dimension: experience_type {
    label: "Contract Type"
    group_label: "Payroll Information"
    description: "The type of employee contract"
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  dimension: cycle_type {
    label: "Cycle Type"
    group_label: "Payroll Information"
    description: "The frequency of payroll cycle"
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
  }

  dimension: country {
    label: "Country"
    group_label: "Payroll Information"
    description: "The country of the employee"
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: package_type {
    label: "Package Type"
    group_label: "Payroll Information"
    description: "The package present in payroll"
    type: string
    sql: ${TABLE}."PACKAGE_TYPE" ;;
  }

  dimension: payroll_event_external_type {
    label: "Payroll Event Type"
    group_label: "Payroll Information"
    description: "The type of payroll cycle"
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_TYPE" ;;
  }

  dimension: upload_status {
    label: "Payroll Package Upload Status"
    group_label: "Payroll Information"
    type: string
    sql: ${TABLE}."UPLOAD_STATUS" ;;
  }

  dimension: description {
    label: "Payroll Package Description"
    group_label: "Payroll Information"
    type: string
    description: "Description of payroll package created by PRMs"
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: uploader_email {
    label: "Uploader Email"
    group_label: "Payroll Information"
    type: string
    description: "Email of the user that uploaded the payroll package"
    sql: ${TABLE}.uploader_email ;;
  }

  dimension: uploader_job_title {
    label: "Uploader Job Title"
    group_label: "Payroll Information"
    type: string
    description: "Job title of the payroll package uploader"
    sql: ${TABLE}.uploader_job_title ;;
  }

  dimension: is_payroll_entity_setting_active {
    label: "Is Entity Active"
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension: has_embedded_payroll_enabled {
    label: "Is Embedded Payroll Enabled"
    group_label: "Flags"
    description: "Inform if the entity of the payroll package has embedded payroll feature enabled"
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
  }

  dimension: is_soft_gp_enabled {
    label: "Is Soft GP Enabled"
    group_label: "Flags"
    type: yesno
    description: "Boolean field to identify whether the G2N Package was uploaded from a third party"
    sql: ${TABLE}."IS_SOFT_GP_ENABLED" ;;
  }

  dimension: vendor {
    type: string
    label: "Vendor"
    group_label: "Payroll Information"
    sql: ${TABLE}.vendor ;;
    description: "Payroll software vendor integration used to upload payslip package"
  }

  dimension: payroll_event_external_version {
    type: string
    label: "Payroll Version"
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_event_external_version ;;
    description: "Reference to the payroll event version in employment service. Each rejection and reversion created another payroll version"
  }

  dimension: has_payroll_vendor_integration {
    type: yesno
    label: "Has Payroll Vendor Integration"
    group_label: "Flags"
    sql: ${TABLE}.has_payroll_vendor_integration ;;
    description: "TRUE/Yes if the payslip package was uploaded through vendor integration. This is only valid for packages types GPPayslips and payslips"
  }

  dimension: is_uploader_prm {
    label: "Is Uploader PRM"
    description: "YES/TRUE if the package uploader is PRM"
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_uploader_prm ;;
  }


#########################
#---CUSTOM DIMENSIONS---#
#########################


#################
#--- MEASURES ---#
#################

  measure: count {
    label: "Count of Payroll Package"
    type: count
    drill_fields: [detail_payroll*]
  }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}
