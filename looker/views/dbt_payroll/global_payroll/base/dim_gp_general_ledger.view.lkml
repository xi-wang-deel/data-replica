view: dim_gp_general_ledger {
  label: "dim_gp_general_ledger"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_gp_general_ledger
    -- if prod -- analytics.dbt_payroll.dim_gp_general_ledger
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date:11-nov-23;;
## Updated date:11-nov-23;;
## Description:'View model with information for General Ledger templates created by entities';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [payroll_legal_entity_id, payroll_package_external_id, consolidation_type, posting_date_type, file_generation_format, gp_gl_template_name]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: gp_gl_template_id {
    group_label: "ID"
    type: string
    sql: ${TABLE}.gp_gl_template_id ;;
    description: "The template ID used in the GP General Ledger report"
  }

  dimension: gp_gl_report_id {
    group_label: "ID"
    type: string
    sql: ${TABLE}.gp_gl_report_id ;;
    description: "General Ledger report id"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "The payroll entity ID for each GP General Ledger report"
  }

  dimension: payroll_package_external_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.payroll_package_external_id ;;
    description: "The payroll package ID for the GP General Ledger report. FK to connect to the PK of the payroll package models"
  }

  dimension: consolidation_type {
    type: string
    group_label: "GL Template"
    sql: ${TABLE}.consolidation_type ;;
    description: "Consolidation type of the report template, one of enum GlobalLedgerReportConsolidationType"
  }

  dimension: posting_date_type {
    type: string
    group_label: "GL Template"
    sql: ${TABLE}.posting_date_type ;;
    description: "Posting date of the report template, one of enum GlobalLedgerPostingDate"
  }

  dimension: file_generation_format {
    type: string
    group_label: "GL Template"
    sql: ${TABLE}.file_generation_format ;;
    description: "File generation format of the report template, one of enum GlobalLedgerFileGenerationFormat"
  }

  dimension: category {
    type: string
    group_label: "GL Template"
    sql: ${TABLE}.category ;;
    description: "Category of the report template, one of enum GlobalLedgerReportCategory"
  }

  dimension: gp_gl_template_name {
    type: string
    group_label: "GL Template"
    sql: ${TABLE}.gp_gl_template_name ;;
    description: "Name of the report template, defined by the user"
  }

  dimension_group: template_created_at {
    type: time
    group_label: "Data Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_created_at ;;
    description: "Timestamp of the moment when the GL template was created"
  }

  dimension_group: report_created_at {
    type: time
    group_label: "Data Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.report_created_at ;;
    description: "Global Ledger report creation timestamp"
  }

  dimension_group: report_updated_at {
    type: time
    group_label: "Data Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.report_updated_at ;;
    description: "Timestamp of the last update of the GP General Ledger record"
  }

  dimension_group: template_updated_at {
    type: time
    group_label: "Data Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_updated_at ;;
    description: "Timestamp of the moment when the GL template was last updated"
  }

  dimension_group: template_deleted_at {
    type: time
    group_label: "Data Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_deleted_at ;;
    description: "Timestamp of the moment when the GL template was deleted"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    label: "Count of templates"
    description: "Total number of templates created by an entity"
    drill_fields: [detail*]
  }

#}

}
