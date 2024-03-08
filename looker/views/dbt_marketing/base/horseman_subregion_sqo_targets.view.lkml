view: horseman_subregion_sqo_targets {
  sql_table_name: dbt_marketing.horseman_subregion_sqo_targets ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'RAMAZAN_BASARAN' ;;
## Created date:03/08/24;;
## Updated date:03/08/24;;
## Description:'';;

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

  dimension: horseman_subregion_month_id {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.horseman_subregion_month_id ;;
    description: "Primary key"
  }

  dimension: target_month {
    type: date
    sql: ${TABLE}.target_month ;;
    description: "Calendar month of target"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - that are defined by RevOps team - AMS, EMEA, BRAZIL or APAC"
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}.subregion ;;
    description: "Subregion of target - that are defined by RevOps team - UKI, BENELUX, DACH, LATAM NON-BRAZIL etc."
  }

  dimension: horseman {
    type: string
    sql: ${TABLE}.horseman ;;
    description: "Horseman of target - Inbound Marketing Direct, Inbound Marketing Influenced, Inbound Product, Inbound Partner, Inbound Partner Influenced, Outbound SDR, Outbound AE"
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

  measure: sqo_target {
    label: "SQO Target"
    type: sum
    sql:${TABLE}.sqo_target ;;
    value_format_name: decimal_0
    description: "Sales Qualified Opportunity(SQO) target value"
    sql_distinct_key: ${horseman_subregion_month_id} ;;
  }

#}

}
