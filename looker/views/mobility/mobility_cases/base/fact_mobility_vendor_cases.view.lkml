view: fact_mobility_vendor_cases {
  sql_table_name: 
   -- if dev -- dev_analytics.mobility.fact_mobility_vendor_cases
   -- if prod -- analytics.mobility.fact_mobility_vendor_cases
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:09/02/25;;
## Updated date:09/02/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: vendor_case_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.vendor_case_id ;;
    description: "The unique identifier for the vendor case and primary key."
  }

  dimension: vendor_id {
    type: string
    sql: ${TABLE}.vendor_id ;;
    description: "The ID of the vendor associated with the case."
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "The unique identifier for the case."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Generic ID through which this model can belong to multiple other models (Polymorphism)."
  }

  dimension: vendor_case_current_status {
    type: string
    sql: ${TABLE}.vendor_case_current_status ;;
    description: "The current status of the vendor case."
  }

  dimension_group: case_accepted_at {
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
    sql: ${TABLE}.case_accepted_at ;;
    description: "The timestamp when the case was accepted."
  }

  dimension: hours_accepted_since_assigning {
    type: number
    sql: ${TABLE}.hours_accepted_since_assigning ;;
    description: "The number of hours between the case being assigned and accepted."
  }

  dimension: case_accepted_within_sla {
    type: yesno
    sql: ${TABLE}.case_accepted_within_sla ;;
    description: "Indicates whether the case was accepted within the SLA (Service Level Agreement) time frame."
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "The reason for rejecting the vendor case, if applicable."
  }

  dimension: rejection_details {
    type: string
    sql: ${TABLE}.rejection_details ;;
    description: "Additional details about the rejection of the vendor case."
  }

  dimension: sla_notification_status {
    type: string
    sql: ${TABLE}.sla_notification_status ;;
    description: "The status of SLA (Service Level Agreement) notifications for the vendor case."
  }

  dimension_group: expected_completion_date {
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
    sql: ${TABLE}.expected_completion_date ;;
    description: "The expected completion date for the vendor case."
  }

  dimension: note {
    type: string
    sql: ${TABLE}.note ;;
    description: "Notes or comments associated with the vendor case."
  }

  dimension_group: vendor_case_created_at {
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
    sql: ${TABLE}.vendor_case_created_at ;;
    description: "The timestamp when the vendor case was created."
  }

  dimension_group: vendor_case_updated_at {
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
    sql: ${TABLE}.vendor_case_updated_at ;;
    description: "The timestamp when the vendor case was last updated."
  }

#}

}
