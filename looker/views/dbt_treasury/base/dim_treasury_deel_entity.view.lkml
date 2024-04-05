view: dim_treasury_deel_entity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.dim_treasury_deel_entity
    -- if prod -- analytics.dbt_treasury.dim_treasury_deel_entity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'TMS Legal Entities';;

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

  dimension: treasury_legal_entity_id {
    type: number
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.treasury_legal_entity_id ;;
    description: "Unique identifier for the LE"
  }

  dimension: legal_entity_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: ""
  }

  dimension: owner_email {
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Shows the LE owners' email"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Shows the LE country"
  }

  dimension: address {
    type: string
    sql: ${TABLE}.address ;;
    description: "Shows the LE address"
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "Shows the LE city"
  }

  dimension: display_name {
    type: string
    sql: ${TABLE}.display_name ;;
    description: "Shows the LE display name"
  }

  dimension: legal_name {
    type: string
    sql: ${TABLE}.legal_name ;;
    description: "Shows the LE Legal Name"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "Shows the LE State"
  }

  dimension: zip_code {
    type: string
    sql: ${TABLE}.zip_code ;;
    description: "Shows the LE zip code"
  }

  dimension: vat_id {
    type: string
    sql: ${TABLE}.vat_id ;;
    description: "Shows the LE VAT id"
  }

  dimension: tax_code {
    type: string
    sql: ${TABLE}.tax_code ;;
    description: "Shows the LE Tax Code"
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
    description: "Timestamp for financial account creation"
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
