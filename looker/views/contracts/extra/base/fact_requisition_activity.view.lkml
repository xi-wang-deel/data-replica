view: fact_requisition_activity {
  sql_table_name:
   -- if dev -- dev_analytics.extras.fact_requisition_activity
   -- if prod -- analytics.extras.fact_requisition_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{
  ## Owner:'JAVIER_GISMERO' ;;
  ## Created date:04/21/25;;
  ## Updated date:04/21/25;;
  ## Description:'';;
#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: unique_key {
      hidden: yes
      type: string
      sql: ${TABLE}.unique_key ;;
      description: "Unique key based on requisition_id and date"
    }

    dimension_group: date {
      group_label: "Dates"
      type: time
      timeframes: [date, week, month, quarter, year]
      sql: ${TABLE}.date ;;
      description: "Given date"
    }

    dimension: is_month_last_day_or_now {
      group_label: "Metadata"
      type: number
      sql: ${TABLE}.is_month_last_day_or_now ;;
      description: "True if given date is the last day of the month or current date"
    }

    dimension: requisition_id {
      group_label: "Identifiers"
      type: number
      sql: ${TABLE}.requisition_id ;;
      description: "PK of the table"
    }

    dimension: public_id {
      group_label: "Identifiers"
      type: string
      sql: ${TABLE}.public_id ;;
      description: "System public id"
    }

    dimension: organization_id {
      group_label: "Identifiers"
      type: number
      sql: ${TABLE}.organization_id ;;
      description: "Reference to the Organization entity"
    }

    dimension: approval_policy_id {
      group_label: "Identifiers"
      type: number
      sql: ${TABLE}.approval_policy_id ;;
      description: "Reference to the ApprovalPolicies entity"
    }

    dimension: created_by_id {
      group_label: "Identifiers"
      type: number
      sql: ${TABLE}.created_by_id ;;
      description: "Reference to the Profile entity"
    }

    dimension: updated_by_id {
      group_label: "Identifiers"
      type: number
      sql: ${TABLE}.updated_by_id ;;
      description: "Reference to the Profile entity"
    }

    dimension: title {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.title ;;
      description: "Requisition title"
    }

    dimension: job_description {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.job_description ;;
      description: "Job description"
    }

    dimension: locations {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.locations ;;
      description: "List of locations position open at"
    }

    dimension: quantity {
      group_label: "Requisition Info"
      type: number
      sql: ${TABLE}.quantity ;;
      description: "Requisition position quantity"
    }

    dimension: yoe_min {
      group_label: "Requisition Info"
      type: number
      sql: ${TABLE}.yoe_min ;;
      description: "Minimum year of experience for position"
    }

    dimension: contract_type {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.contract_type ;;
      description: "List of possible contract types"
    }

    dimension: contract_length_type {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.contract_length_type ;;
      description: "Length of contract"
    }

    dimension: employment_type {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.employment_type ;;
      description: "Employment type"
    }

    dimension: work_mode {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.work_mode ;;
      description: "Requisition work mode"
    }

    dimension: hours_per_month {
      group_label: "Requisition Info"
      type: number
      sql: ${TABLE}.hours_per_month ;;
      description: "Hours per month if part-time contract"
    }

    dimension: currency {
      group_label: "Compensation"
      type: string
      sql: ${TABLE}.currency ;;
      description: "Rate currency of requisition salary range"
    }

    dimension: rate_scale {
      group_label: "Compensation"
      type: string
      sql: ${TABLE}.rate_scale ;;
      description: "Rate scale of requisition salary range"
    }

    dimension: rate_min {
      group_label: "Compensation"
      type: string
      sql: ${TABLE}.rate_min ;;
      description: "Min rate of requisition salary range"
    }

    dimension: rate_max {
      group_label: "Compensation"
      type: string
      sql: ${TABLE}.rate_max ;;
      description: "Max rate of requisition salary range"
    }

    dimension: close_reason {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.close_reason ;;
      description: "Close reason for requisition"
    }

    dimension: close_note {
      group_label: "Requisition Info"
      type: string
      sql: ${TABLE}.close_note ;;
      description: "Free text close note for requisition"
    }

    dimension_group: start_date {
      group_label: "Dates"
      type: time
      timeframes: [time, date, week, month, quarter, year]
      sql: ${TABLE}.start_date ;;
      description: "Timestamp when contract will start"
    }

    dimension_group: end_date {
      group_label: "Dates"
      type: time
      timeframes: [time, date, week, month, quarter, year]
      sql: ${TABLE}.end_date ;;
      description: "Timestamp when contract potentially will end"
    }

    dimension_group: created_at {
      group_label: "Dates"
      type: time
      timeframes: [time, date, week, month, quarter, year]
      sql: ${TABLE}.created_at ;;
      description: "Creation date of the requisition"
    }

#}
}
