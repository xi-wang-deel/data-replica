view: dim_mobility_document_types {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.dim_mobility_document_types
   -- if prod -- analytics.mobility.dim_mobility_document_types
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/02/24;;
## Updated date:04/02/24;;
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

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    primary_key: yes
    description: "Unique ID for the Record"
  }

  dimension: document_type_name {
    type: string
    sql: ${TABLE}.document_type_name ;;
    description: "Name of the document type"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country for which the document type is valid"
    map_layer_name: countries
  }

  dimension: support_type {
    type: string
    sql: ${TABLE}.support_type ;;
    description: "What contract types does this document type support"
  }

  dimension: estimated_timeline {
    type: string
    sql: ${TABLE}.estimated_timeline ;;
    description: "How long does the document type take to obtain"
  }

  dimension: validity {
    type: string
    sql: ${TABLE}.validity ;;
    description: "Timeline for the document type validity"
  }

  dimension: fee_currency {
    type: string
    sql: ${TABLE}.fee_currency ;;
    description: "Currency in which the fee is charged"
  }

  dimension: fee {
    type: number
    sql: ${TABLE}.fee ;;
    description: "How much does obtaining the document type cost"
  }

  dimension: is_available_to_sponsor {
    type: yesno
    sql: ${TABLE}.is_available_to_sponsor ;;
    description: "Boolean for can a company sponsor this document type"
  }

  dimension: visa_supports_eor {
    type: yesno
    sql: ${TABLE}.visa_supports_eor ;;
    description: "Boolean for the visa supporting EOR contracts"
  }

  dimension: visa_supports_standalone {
    type: yesno
    sql: ${TABLE}.visa_supports_standalone ;;
    description: "Boolean for the visa supporting standalone"
  }

  dimension: visa_supports_self_sponsored {
    type: yesno
    sql: ${TABLE}.visa_supports_self_sponsored ;;
    description: "Boolean for the visa supporting self sponsor"
  }

  dimension: country_eor_visa_supports {
    type: number
    sql: ${TABLE}.country_eor_visa_supports ;;
    description: "Number EOR Visas the Country Supports"
  }

  dimension: country_standalone_visa_supports {
    type: number
    sql: ${TABLE}.country_standalone_visa_supports ;;
    description: "Number Standalone Visas the Country Supports"
  }

  dimension: country_self_sponsor_visa_supports {
    type: number
    sql: ${TABLE}.country_self_sponsor_visa_supports ;;
    description: "Number Self sponsor Visas the Country Supports"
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
    description: "timestamp for record creation"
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
    description: "timestamp for record last update"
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
