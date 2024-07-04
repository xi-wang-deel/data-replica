view: shield_approvals {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_shield.shield_approvals
   -- if prod -- analytics.dbt_deel_shield.shield_approvals
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:07/04/24;;
## Updated date:07/04/24;;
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

  dimension: shield_approval_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.shield_approval_id ;;
    description: "Id of the shield approval"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Reference to contract for approve"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of auto approve auto_approved/manually_approved"
  }

  dimension: contract_name {
    type: string
    sql: ${TABLE}.contract_name ;;
    description: "If need replace something in contract name"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "If need replace something in job title"
  }

  dimension: contract_scope {
    type: string
    sql: ${TABLE}.contract_scope ;;
    description: "If need replace something in contract scope"
  }

  dimension: notice_period {
    type: string
    sql: ${TABLE}.notice_period ;;
    description: "If the notice period needs review"
  }

  dimension: special_clauses {
    type: string
    sql: ${TABLE}.special_clauses ;;
    description: "If the special clauses needs review"
  }

  dimension: additional_documents {
    type: string
    sql: ${TABLE}.additional_documents ;;
    description: "If the additional documents needs review"
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: "If the seniority level needs review"
  }

  dimension: wav_review {
    type: string
    sql: ${TABLE}.wav_review ;;
    description: "If the wav needs review"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Represent is active approve or not"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of the creation of the shield agreement"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of the update to shield approval"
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
