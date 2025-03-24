view: dim_ba_benefit_providers_per_country {
  sql_table_name:
    -- if dev -- dev_analytics.benefits.dim_ba_benefit_providers_per_country
    -- if prod -- analytics.benefits.dim_ba_benefit_providers_per_country
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:03/29/24;;
## Updated date:03/29/24;;
## Description: Table surfaces available benefits per country and entity. ;;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of Deel Legal Entity corresponding to the country"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Name of Deel Legal Entity corresponding to the country"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2-Letter Country Code"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Country Name"
  }

  dimension: global_providers_health {
    type: string
    sql: ${TABLE}.global_providers_health ;;
    description: "List of Global providers providing health insurance in the country"
  }

  dimension: global_providers_life {
    type: string
    sql: ${TABLE}.global_providers_life ;;
    description: "List of Global providers providing life insurance in the country"
  }

  dimension: global_providers_pension {
    type: string
    sql: ${TABLE}.global_providers_pension ;;
    description: "List of Global providers providing pension benefits in the country"
  }

  dimension: global_providers_meal_voucher {
    type: string
    sql: ${TABLE}.global_providers_meal_voucher ;;
    description: "List of Global providers providing meal voucher benefits in the country"
  }

  dimension: global_providers_fertility {
    type: string
    sql: ${TABLE}.global_providers_fertility ;;
    description: "List of Global providers providing fertility benefits in the country"
  }

  dimension: global_providers_mental_health {
    type: string
    sql: ${TABLE}.global_providers_mental_health ;;
    description: "List of Global providers providing mental health benefits in the country"
  }

  dimension: local_providers_health {
    type: string
    sql: ${TABLE}.local_providers_health ;;
    description: "List of local providers providing health insurance in the country"
  }

  dimension: local_providers_life {
    type: string
    sql: ${TABLE}.local_providers_life ;;
    description: "List of local providers providing life insurance in the country"
  }

  dimension: local_providers_pension {
    type: string
    sql: ${TABLE}.local_providers_pension ;;
    description: "List of local providers providing pension benefits in the country"
  }

  dimension: local_providers_meal_voucher {
    type: string
    sql: ${TABLE}.local_providers_meal_voucher ;;
    description: "List of local providers providing meal voucher benefits in the country"
  }

  dimension: local_providers_fertility {
    type: string
    sql: ${TABLE}.local_providers_fertility ;;
    description: "List of local providers providing fertility benefits in the country"
  }

  dimension: local_providers_mental_health {
    type: string
    sql: ${TABLE}.local_providers_mental_health ;;
    description: "List of local providers providing mental health benefits in the country"
  }

  dimension: is_internal {
    label: "Is internal Deel entity"
    type: yesno
    sql: ${TABLE}.is_internal ;;
    description: "Flag (Y/N) indicating if an EOR entity is Deel internal"
  }

#}

}
