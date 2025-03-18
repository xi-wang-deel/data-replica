view: shield_au_tax_data {
  sql_table_name:
   -- if dev -- dev_analytics.shield.shield_au_tax_data
   -- if prod -- analytics.shield.shield_au_tax_data
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:03/18/25;;
## Updated date:03/18/25;;
## Description:'This view contains more detailed information on the COR AU Workers Pension/tax funds from their questionnaire';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: tax_data_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.tax_data_id ;;
    description: "PK of the table"
  }

  dimension: profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.profile_id ;;
    description: "Reference to the Profile whom the tax data is for"
  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the Contract with respect to which the tax data is for"
  }

  dimension: tax_data_type {
    type: string
    group_label: "Tax Data Info"
    sql: ${TABLE}.tax_data_type ;;
    description: "The type of the tax data (SMSF, APRA_RSA, BY_EMPLOYER)"
  }

  dimension_group: created_at {
    type: time
    group_label: "Tax Data Dates"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the record is created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Tax Data Dates"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record is updated"
  }

  dimension: data {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.data ;;
    description: "The tax data which will be used to calculate the taxes"
  }

#}

}
