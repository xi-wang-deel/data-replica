view: adverse_media_articles {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.adverse_media_articles
  -- if prod -- analytics.dbt_machine_learning.adverse_media_articles
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

#}


##################
#------SETS------#
##################

#{



#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: adverse_media_words {
    type: string
    sql: ${TABLE}.adverse_media_words ;;
  }
  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id" ;;
  }
  dimension: publish_date {
    type: string
    sql: ${TABLE}.publish_date ;;
  }
  # dimension_group: saved {
  #   type: time
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: ${TABLE}."SAVED_AT" ;;
  # }
  dimension: score {
    type: number
    sql: ${TABLE}.score ;;
  }
  dimension: sentiment {
    type: string
    sql: ${TABLE}.sentiment ;;
  }
  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
  }
  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
  }
  dimension: saved_at_date {
    type: string
    sql: date(${TABLE}.saved_at) ;;
  }
  # Goes 1 week back from saved_at and returns the monthly week in date format.
  # Represents the week for which the pipeline has ran.
  dimension: run_for_week {
    type: string
    sql: CONCAT(
        'Week ',
        CAST(
          (DATE_PART(WEEK, DATE_TRUNC(WEEK, DATEADD(DAY, -7, ${TABLE}.saved_at))) - DATE_PART(WEEK, DATE_TRUNC(MONTH, DATEADD(DAY, -7, ${TABLE}.saved_at))) + 1)
        AS STRING),
        ' ',
        TO_VARCHAR(DATEADD(DAY, -7, ${TABLE}.saved_at), 'Mon YYYY')
    ) ;;
  }

  #}

##################
#---MEASURES  ---#
##################


  measure: count {
    type: count
    drill_fields: [organization_id, company_name, publish_date, adverse_media_words, sentiment, score, title, description, url]
  }
}
