view: dim_gp_client_input_files {
  label: "dim_gp_client_input_files"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_gp_client_input_files
    -- if prod -- analytics.dbt_payroll.dim_gp_client_input_files
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 11/01/23;;
## Updated date: 11/01/23;;
## Description: 'View model with the client payroll input files data per legal entity and payroll event';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      legal_entity_id,
      payroll_event_external_id,
      file_name,
      file_description,
      file_status
    ]
  }

  parameter: date_granularity {
    type: unquoted
    default_value: "date"
    allowed_value: {
      label: "Date"
      value: "date"
    }
    allowed_value: {
      label: "Week"
      value: "week"
    }
    allowed_value: {
      label: "Month"
      value: "month"
    }
    allowed_value: {
      label: "Year"
      value: "year"
    }
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: client_payroll_input_file_id {
    primary_key: yes
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_payroll_input_file_id ;;
    description: "Primary key for the table"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Unique public uuid identifier"
  }

  dimension: uploader_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.uploader_id ;;
    description: "ID of the uploader, references uploader_id in payroll_packages table"
  }

  dimension: legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "The legal entity this file is attached to"
  }

  dimension: payroll_event_external_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_external_id ;;
    description: "ID of the related event on EMS"
  }

  dimension: payroll_automation_external_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_automation_external_id ;;
    description: "ID of the related payroll file automation on EMS"
  }

  dimension: file_name {
    type: string
    group_label: "File information"
    sql: ${TABLE}.file_name ;;
    description: "Name of the file as stored on S3"
  }

  dimension: file_description {
    type: string
    group_label: "File information"
    sql: ${TABLE}.file_description ;;
    description: "Description of the file"
  }

  dimension: file_status {
    type: string
    group_label: "File information"
    sql: ${TABLE}.file_status ;;
    description: "Status of the file"
  }

  dimension: file_type {
    type: string
    group_label: "File information"
    sql: ${TABLE}.file_type ;;
    description: "Type of the payroll input file based on predefined ENUM values"
  }

  dimension: automation_result {
    type: string
    group_label: "File information"
    sql: ${TABLE}.automation_result ;;
    description: "Log of automation result"
  }

  dimension_group: created_at {
    type: time
    group_label: "Date fields"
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
    description: "Timestamp of when the record was created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Date fields"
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
    description: "Timestamp of when the record was last updated"
  }

  dimension_group: deleted_at {
    type: time
    group_label: "Date fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp of when the record was soft deleted"
  }

  dimension: dynamic_created_at {
    type: string
    label: "Dynamic Created At"
    group_label: "Dynamic Dimension"
    label_from_parameter: date_granularity
    sql:
      {% if date_granularity._parameter_value == "date" %} ${created_at_date}
      {% elsif date_granularity._parameter_value == "week" %} ${created_at_week}
      {% elsif date_granularity._parameter_value == "month" %} ${created_at_month}
      {% elsif date_granularity._parameter_value == "year" %} ${created_at_year}
      {% else %} ${created_at_date}
      {% endif %};;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    label: "Count of files uploaded"
    type: count
    description: "Count of files uploaded per client"
    drill_fields: [detail*]
  }

#}

}
