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

  measure: count_pricings_synced_from_cpq {
    type: count_distinct
    sql: ${pricing_applied_id} ;;
    drill_fields: [detail*]
    filters: [pricing_plan_name: "Pricing synced from CPQ"]
    description: "Count pricings synced from CPQ"
  }

  measure: pct_pricings_synced_from_cpq {
    type: number
    label: "Share of Pricings Synced From CPQ"
    sql: div0(${count_pricings_synced_from_cpq}, ${count}) ;;
    drill_fields: [detail*]
    description: "The share of pricings synced from CPQ"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
