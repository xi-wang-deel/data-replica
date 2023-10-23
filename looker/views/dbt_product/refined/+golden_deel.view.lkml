include: "/looker/views/dbt_product/base/golden_deel.view.lkml"
view: +golden_deel {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/20/23;;
## Updated date:10/23/23;;
## Description: This refined view for model that aims to track usage / adoption of all Deel features per organization.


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
    fields: [
      organization_id,
      legal_company_name_clean,
      ic_workflows_usage_level,
      ic_equipment_usage_level,
      ic_autopay_usage_level
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: ic_workflows_usage_level {
    type: string
    label: "IC workflows - usage level"
    group_label: "IC: Workflows"
    sql:  case
              when ${total_active_workflows_per_org}  = 0 then 'no_adoption'
              when ${total_active_workflows_per_org}  < 4 then 'ok'
              when ${total_active_workflows_per_org}  >= 4 then 'good'
          end ;;
    description: "Usage level of WORKFLOWS feature. Thresholds are agreed by stakeholders."
  }

  dimension: ic_equipment_usage_level {
    type: string
    label: "IC equipment - usage level"
    group_label: "IC: Equipment"
    sql:  case
              when ${pct_active_ic_contracts_with_equipment} = 0 then 'no_adoption'
              when ${pct_active_ic_contracts_with_equipment} < 0.02 then 'ok'
              when ${pct_active_ic_contracts_with_equipment} >= 0.02 then 'good'
          end ;;
    description: "Usage level of EQUIPMENT feature. Thresholds are agreed by stakeholders."
  }

  dimension: ic_autopay_usage_level {
    type: string
    label: "IC autopay - usage level"
    group_label: "IC: Autopay"
    sql:  case
              when ${pct_active_ic_contracts_with_autopay} = 0 then 'no_adoption'
              when ${pct_active_ic_contracts_with_autopay} < 0.2 then 'ok'
              when ${pct_active_ic_contracts_with_autopay} >= 0.2 then 'good'
          end ;;
    description: "Usage level of AUTOPAY feature. Thresholds are agreed by stakeholders."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count organizations"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
