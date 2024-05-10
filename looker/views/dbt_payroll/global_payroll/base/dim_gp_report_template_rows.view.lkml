view: dim_gp_report_template_rows {
  label: "dim_gp_report_template_rows"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.dim_gp_report_template_rows
   -- if prod -- analytics.dbt_payroll.dim_gp_report_template_rows
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/10/24;;
## Updated date: 05/10/24;;
## Description: 'Dim model with GP (global payroll) report item templates and templates rows dimensions. Cliend could download the template to bulk edit payroll report';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      legal_entity_name,
      payroll_legal_entity_id,
      organization_name,
      template_name,
      template_created_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_report_item_template_row_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_item_template_row_id ;;
    description: "Table PK"
  }

  dimension: payroll_report_column_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_column_id ;;
    description: "Reference to payroll report column model"
  }

  dimension: payroll_report_item_template_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_item_template_id ;;
    description: "Table PK. Identify the payroll report template"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference for entity model"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to organization model"
  }

  dimension: template_name {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.template_name ;;
    description: "Name of the template to be downloaded"
  }

  dimension: number_separator {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.number_separator ;;
    description: "Template separator in the csv file"
  }

  dimension: header_position {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.header_position ;;
    description: "Identify the position of the template header"
  }

  dimension: column_name {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.column_name ;;
    description: "Column name in the template payroll report template file"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: organization_name {
    type: string
    group_label: "Template Information"
    sql: ${TABLE}.organization_name ;;
    description: "Organization name"
  }

  dimension: header_rows {
    type: number
    group_label: "Template Information"
    sql: ${TABLE}.header_rows ;;
    description: ""
  }

  dimension: should_not_map {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.should_not_map ;;
    description: "TRUE if the record should not be mapped to the G2N report"
  }

  dimension: is_templated_deleted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_templated_deleted ;;
    description: "TRUE if the record was deleted in data source"
  }

  dimension: is_template_row_deleted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_template_row_deleted ;;
    description: "TRUE if the record was deleted in data source"
  }

  dimension_group: template_created_at {
    type: time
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
    description: "Template creation date"
  }

  dimension_group: template_row_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_row_created_at ;;
    description: "Template last update date"
  }

  dimension_group: template_deleted_at {
    type: time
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
    description: "Template deletion date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    description: ""
    type: count
    drill_fields: [detail*]
  }

#}

}
