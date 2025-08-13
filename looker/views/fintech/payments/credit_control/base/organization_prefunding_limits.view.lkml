view: organization_prefunding_limits {
  sql_table_name: 
   -- if dev -- dev_analytics.payments.organization_prefunding_limits
   -- if prod -- analytics.payments.organization_prefunding_limits
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/11/25;;
## Updated date:08/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: prefunding_limit_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.prefunding_limit_id ;;
    description: "PK"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Org id the limit has been set for"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency the limit has been set in"
  }

  dimension: max_amount {
    type: number
    sql: ${TABLE}.max_amount ;;
    description: "Max amount set for the limit"
  }

  dimension: month {
    type: date
    sql: ${TABLE}.month ;;
    description: "Month the limit was set for -> always next month, as it's the only month engineering ingests"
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
    description: "Date when the limit was created"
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
    description: "Date when the limit was updated"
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

#}

}