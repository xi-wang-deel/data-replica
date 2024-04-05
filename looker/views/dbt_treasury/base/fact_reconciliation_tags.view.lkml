view: fact_reconciliation_tags {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.fact_reconciliation_transaction_tags
    -- if prod -- analytics.dbt_treasury.fact_reconciliation_transaction_tags
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'Table with tag associated to each TMS reconciliation transaction';;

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

  dimension: reconciliation_transaction_tag_id {
    type: number
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.reconciliation_transaction_tag_id ;;
    description: "PK"
  }

  dimension: reconciliation_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "Shows the reconciliation id"
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}.tag_name ;;
    description: ""
  }

  dimension: tag_comment {
    type: string
    sql: ${TABLE}.tag_comment ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
