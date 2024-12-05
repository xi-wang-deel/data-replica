view: zd_keywords {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.zd_keywords
  -- if prod -- analytics.dbt_machine_learning.zd_keywords
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIEN_DENES' ;;
## Created date:02/14/23;;
## Updated date:02/14/24;;
## Description:' 'Keywords base table;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ticket_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.ticket_id ;;
    description: "Ticket identifier"
  }

  dimension: problem_statement {
    type: string
    sql: ${TABLE}.problem_statement ;;
    description: "Problem statement extracted from ticket text fields"
  }

  dimension: extract {
    type: string
    sql: ${TABLE}.extract ;;
    description: "One-sentence summary of the problem statement"
  }

  dimension: keywords {
    type: string
    sql: ${TABLE}.keywords ;;
    description: "Set of keywords describing the problem statement"
  }

  dimension: keyword_pair {
    type: string
    sql: ${TABLE}.keyword_pair ;;
    description: "Pair of two best keywords"
  }

  dimension_group: saved {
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
    sql: ${TABLE}.saved_at ;;
    description: "Time at which keywords were extracted"
  }

#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: []
  }

#}

}
