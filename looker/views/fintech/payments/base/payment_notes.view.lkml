view: payment_notes {
  sql_table_name: 
   -- if dev -- dev_analytics.payments.payment_notes
   -- if prod -- analytics.payments.payment_notes
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/14/25;;
## Updated date:08/14/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: note_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.note_id ;;
    description: "Primary key"
  }

  dimension: entity_id {
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "TBD"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "TBD"
  }

  dimension: context {
    type: string
    sql: ${TABLE}.context ;;
    description: "TBD"
  }

  dimension: text {
    type: string
    sql: ${TABLE}.text ;;
    description: "SENSITIVE Generic note framework to store notes related to any db record"
  }

  dimension: entity_type {
    type: string
    sql: ${TABLE}.entity_type ;;
    description: "TBD"
  }

  dimension_group: updated {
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
    description: "TBD"
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: "The UTC timestamp when Fivetran last successfully synced the row."
  }

  dimension_group: created {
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
    description: "TBD"
  }

#}

}