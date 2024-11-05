include: "/looker/views/dbt_product/platform_core/base/fact_legal_entity_calendar_events.view.lkml"

view: +fact_legal_entity_calendar_events {

##################
#---VIEW ADMIN---#
##################

## Owner: luiz.brito
## Created date: 2024-10-05
## Updated date: 2024-10-05
## Description: .


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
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

  measure: count_distinct_entities {
    type: count_distinct
    sql: ${legal_entity_id};;
    description: "Count distinct number of entities"
    value_format_name: decimal_0
  }
#}
}
