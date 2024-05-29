include: "/looker/views/dbt_deel_pricing/base/fact_pricing_applied.view.lkml"
view: +fact_pricing_applied {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 05/14/24
## Updated date: 05/14/24
## Description: Mart model that brings together pricing configurations and pricing applied log records.


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [pricing_id, creator_id, legal_entity_id, product_type, pricing_plan_name
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_pricings_applied_synced_from_cpq {
    type: count_distinct
    sql: ${pricing_applied_id} ;;
    drill_fields: [detail*]
    filters: [pricing_plan_name: "Pricing synced from CPQ"]
    description: "Count pricings applied and synced from CPQ"
  }

  measure: count_pricings_created_synced_from_cpq {
    type: count_distinct
    sql: ${pricing_id} ;;
    drill_fields: [detail*]
    filters: [pricing_plan_name: "Pricing synced from CPQ"]
    description: "Count pricings created and synced from CPQ"
  }

  measure: count_pricings_created {
    type: count_distinct
    sql: ${pricing_id} ;;
    drill_fields: [detail*]
    description: "Count pricings created"
  }

  measure: pct_pricings_applied_synced_from_cpq {
    type: number
    label: "Share of Pricings Applied Synced From CPQ"
    sql: div0(${count_pricings_applied_synced_from_cpq}, ${count}) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "The share of pricings applied and synced from CPQ"
  }

  measure: pct_pricings_created_synced_from_cpq {
    type: number
    label: "Share of Pricings Created Synced From CPQ"
    sql: div0(${count_pricings_created_synced_from_cpq}, ${count_pricings_created}) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "The share of pricings created and synced from CPQ"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
