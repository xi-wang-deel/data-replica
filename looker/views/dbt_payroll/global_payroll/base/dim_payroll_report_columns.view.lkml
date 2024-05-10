view: dim_payroll_report_columns {
  label: "dim_payroll_report_columns"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.dim_payroll_report_columns
   -- if prod -- analytics.dbt_payroll.dim_payroll_report_columns
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/10/24;;
## Updated date: 05/10/24;;
## Description: 'Table with payroll report column dimensions';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_report_column_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_column_id ;;
    description: "Table PK"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference to legal entity model"
  }

  dimension: description {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.description ;;
    description: "Item description"
  }

  dimension: sub_category {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.sub_category ;;
    description: ""
  }

  dimension: client_payroll_report_label {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.client_payroll_report_label ;;
    description: "Will replace label on client report if provided"
  }

  dimension: employer_cost_type {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.employer_cost_type ;;
    description: "Embedded Payroll Funding Breakdown Employer Cost Type"
  }

  dimension: label {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.label ;;
    description: ""
  }

  dimension: system_name {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.system_name ;;
    description: ""
  }

  dimension: tooltip {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.tooltip ;;
    description: ""
  }

  dimension: type {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.type ;;
    description: "Report type"
  }

  dimension: unit_of_measure {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.unit_of_measure ;;
    description: "Unit measure of the payroll report column"
  }

  dimension: countries {
    type: string
    group_label: "Report column data"
    sql: ${TABLE}.countries ;;
    description: ""
  }

  dimension: category_order {
    type: number
    group_label: "Report column data"
    sql: ${TABLE}.category_order ;;
    description: ""
  }

  dimension: item_order {
    type: number
    group_label: "Report column data"
    sql: ${TABLE}.item_order ;;
    description: "Item order in report hierarchy"
  }

  dimension: sub_category_order {
    type: number
    group_label: "Report column data"
    sql: ${TABLE}.sub_category_order ;;
    description: ""
  }

  dimension: is_added_to_employer_cost {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_added_to_employer_cost ;;
    description: "TRUE if is added in the amount of employer cost"
  }

  dimension: appears_on_g2n {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.appears_on_g2n ;;
    description: "Whether this column can appear on G2N or not"
  }

  dimension: can_be_recurring {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.can_be_recurring ;;
    description: "Indicates can item be recurring"
  }

  dimension: is_client_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_client_enabled ;;
    description: "Specify if adjustment can be requested by client for off-cycle payment"
  }

  dimension: is_deel_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_deel_enabled ;;
    description: "Specify if adjustment can be enabled by deel-admin for off-cycle payment"
  }

  dimension: is_included_in_g2n_report {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_included_in_g2n_report ;;
    description: "Indicates if column should be included in the Deel G2N report file"
  }

  dimension: is_adjustable {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_adjustable ;;
    description: "Whether this column is adjustable or not"
  }

  dimension: is_global {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_global ;;
    description: "Whether this column is system generated or not"
  }

  dimension: is_supported_in_payroll_report {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_supported_in_payroll_report ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Payroll report column creation date"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Payroll report column last update date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
