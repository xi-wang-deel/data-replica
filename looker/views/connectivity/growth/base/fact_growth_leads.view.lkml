view: fact_growth_leads {
  sql_table_name:
   -- if dev -- dev_analytics.product_growth.fact_growth_leads
   -- if prod -- analytics.product_growth.fact_growth_leads
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:03/06/25;;
## Updated date:03/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submission_id {
    type: string
    sql: ${TABLE}.form_submission_id ;;
    primary_key: yes
    description: "Unique identifier for the form submission event."
  }

  dimension: hubspot_contact_id {
    type: string
    sql: ${TABLE}.hubspot_contact_id ;;
    description: "The unique identifier of Hubspot contacts and functions as the row-level primary key."
  }

  dimension: lead_email {
    type: string
    sql: ${TABLE}.lead_email ;;
    description: "The email address of the contact that was saved in Hubspot."
  }

  dimension: page_path {
    type: string
    sql: ${TABLE}.page_path ;;
    description: "The path of the page where the form was submitted."
  }

  dimension: page_url {
    type: string
    sql: ${TABLE}.page_url ;;
    description: "The URL of the page where the form was submitted."
  }

  dimension: lead_source_detail {
    type: string
    sql: ${TABLE}.lead_source_detail ;;
    description: "The lead_source_detail field from hubspot"
  }

  dimension: lead_source_detail_v2 {
    type: string
    sql: ${TABLE}.lead_source_detail_v2 ;;
    description: "The lead_source_detail_v2 field from hubspot"
  }

  dimension: lead_source_detail_filled {
    type: string
    sql: ${TABLE}.lead_source_detail_filled ;;
    description: "Combined lead source detail using lead_source_detail with fallback to lead_source_details_v2 when needed"
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}.lead_source_detail ;;
    description: "Lead source name resultant of mapping of lead_source_detail to name of the lead source"
  }

  dimension: lead_category {
    type: string
    sql: ${TABLE}.lead_category ;;
    description: "Grouping of lead_sources to generic lead category"
  }

  dimension: event_label {
    type: string
    sql: ${TABLE}.event_label ;;
    description: "Name of the form."
  }

  dimension: lead_status {
    type: string
    sql: ${TABLE}.lead_status ;;
    description: "Lead status in the moment that they filled the Hubspot form."
  }

  dimension_group: form_submitted_at {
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
    sql: ${TABLE}.form_submitted_at ;;
    description: "Timestamp when the form was submitted."
  }

#}


#################
#--- MEASURES---#
#################

#{
  measure: count_form_submissions {
    type: count
    description: "Count of entries in the table, each row represents a form submission"
    value_format_name: decimal_0
  }
#}
}
