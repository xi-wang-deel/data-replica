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

  dimension: contact_email {
    type: string
    sql: ${TABLE}.contact_email ;;
    description: "The email address of the contact."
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

  dimension: first_url_visited {
    type: string
    sql: ${TABLE}.first_url_visited ;;
    description: "The first URL visited by the contact."
  }

  dimension: last_url_visited {
    type: string
    sql: ${TABLE}.last_url_visited ;;
    description: "The last URL visited by the contact."
  }

  dimension: event_label {
    type: string
    sql: ${TABLE}.event_label ;;
    description: "Name of the form."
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
