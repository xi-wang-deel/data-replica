view: fact_daily_digest_content {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_emails.fact_daily_digest_content
   -- if prod -- analytics.dbt_emails.fact_daily_digest_content
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/22/24;;
## Updated date:04/22/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [email_id,
      email_content,
      value_number
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: email_id {
    type: number
    sql: ${TABLE}.email_id ;;
    description: "foreign key to the fact emails table"
  }

  dimension: email_content {
    type: string
    sql: ${TABLE}.email_content ;;
    description: "the type of content added to the email"
  }

  dimension: value_number {
    type: string
    sql: ${TABLE}.value_number ;;
    description: "number of times the content is requested"
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "unique if for the record"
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
