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

  parameter: good_adoption_level {
    label: "Good adoption level (default: 2)"
    type: number
    default_value: "2"
    description: "Parameter to control count_organizations_with_good_adoption."
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      legal_company_name_clean,
      organization.csm,
      count_features_adopted_by_organization,
      workflows_usage_level,
      equipment_usage_level,
      autopay_usage_level,
      documents_usage_level,
      org_chart_usage_level,
      deel_hr_usage_level
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: workflows_usage_level {
    type: string
    label: "Workflows - usage level"
    group_label: "All: Workflows"
    sql:  case
              when ${total_active_workflows_per_org}  = 0 then 'no_adoption'
              when ${total_active_workflows_per_org}  < 4 then 'early_adoption'
              when ${total_active_workflows_per_org}  >= 4 then 'adopted'
          end ;;
    description: "Usage level of WORKFLOWS feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: equipment_usage_level {
    type: string
    label: "Equipment - usage level"
    group_label: "All: Equipment"
    sql:  case
              when ${pct_active_contracts_with_equipment} = 0 then 'no_adoption'
              when ${pct_active_contracts_with_equipment} < 0.02 then 'early_adoption'
              when ${pct_active_contracts_with_equipment} >= 0.02 then 'adopted'
          end ;;
    description: "Usage level of EQUIPMENT feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: autopay_usage_level {
    type: string
    label: "Autopay - usage level"
    group_label: "All: Autopay"
    sql:  case
              when ${pct_active_contracts_with_autopay} = 0 then 'no_adoption'
              when ${pct_active_contracts_with_autopay} < 0.02 then 'early_adoption'
              when ${pct_active_contracts_with_autopay} >= 0.02 then 'adopted'
          end ;;
    description: "Usage level of AUTOPAY feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: documents_usage_level {
    type: string
    label: "Documents - usage level"
    group_label: "All: Documents"
    sql:  case
              when ${pct_active_contracts_with_documents} = 0 then 'no_adoption'
              when ${pct_active_contracts_with_documents} < 0.02 then 'early_adoption'
              when ${pct_active_contracts_with_documents} >= 0.02 then 'adopted'
          end ;;
    description: "Usage level of DOCUMENTS feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: org_chart_usage_level {
    type: string
    label: "Org Chart - usage level"
    group_label: "All: Org Chart"
    sql:  case
              when ${is_org_chart_adopted} = 'Yes' then 'adopted'
              else 'no_adoption'
          end ;;
    description: "Usage level of ORG CHART feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: deel_hr_usage_level {
    type: string
    label: "Deel HR - usage level"
    group_label: "All: Deel HR"
    sql:  case
              when ${is_deel_hr_adopted} = 'Yes' then 'adopted'
              else 'no_adoption'
          end ;;
    description: "Usage level of DEEL HR feature. Thresholds are agreed by stakeholders."
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: orange; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  #USAGE LEVELS - SAVE TIME
  dimension: save_time_usage_levels_merged {
    type: string
    hidden: yes
    sql:  ${workflows_usage_level} || ${equipment_usage_level} || ${autopay_usage_level} ;;
    description: "Creates a long string with usage levels of features from save time category."
  }

  dimension: count_save_time_features_adopted_by_organization {
    type: number
    label: "Count SAVE TIME features adopted by organization"
    sql:  coalesce(regexp_count(${save_time_usage_levels_merged} , 'adopted'), 0) ;;
    description: "Count save time features adopted by organization. Feature is adopted when usage level = 'adopted'."
    value_format_name: decimal_0
  }

  #USAGE LEVELS - SAVE MOENEY
  dimension: save_money_usage_levels_merged {
    type: string
    hidden: yes
    sql: ${documents_usage_level} || ${org_chart_usage_level} || ${deel_hr_usage_level} ;;
    description: "Creates a long string with usage levels of features from save money category."
  }

  dimension: count_save_money_features_adopted_by_organization {
    type: number
    label: "Count SAVE MONEY features adopted by organization"
    sql:  coalesce(regexp_count(${save_money_usage_levels_merged} , 'adopted'), 0) ;;
    description: "Count save money features adopted by organization. Feature is adopted when usage level = 'adopted'."
    value_format_name: decimal_0
  }

  #USAGE LEVELS - EXPERIENCE
  dimension: experience_usage_levels_merged {
    type: string
    hidden: yes
    sql:  null ;;
    description: "Creates a long string with usage levels of features from experience category."
  }

  dimension: count_experience_features_adopted_by_organization {
    type: number
    label: "Count EXPERIENCE features adopted by organization"
    sql:  coalesce(regexp_count(${experience_usage_levels_merged} , 'adopted'), 0) ;;
    description: "Count experience features adopted by organization. Feature is adopted when usage level = 'adopted'."
    value_format_name: decimal_0
  }

  #USAGE LEVELS TOTAL

  dimension: count_features_adopted_by_organization {
    type: number
    label: "Count features adopted by organization"
    sql:  ${count_experience_features_adopted_by_organization} + ${count_save_money_features_adopted_by_organization} + ${count_save_time_features_adopted_by_organization} ;;
    description: "Count features adopted by organization. Feature is adopted when usage level = 'adopted'."
    value_format_name: decimal_0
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

  measure: count_organizations_with_good_adoption {
    type: count_distinct
    sql: iff(${count_features_adopted_by_organization} >= {% parameter good_adoption_level %}, ${organization_id}, null) ;;
    drill_fields: [detail*]
    description: "Count organizations with good feature adoption. Use good_adoption_level parameter to control the threshold."
  }

  measure: pct_organizations_with_good_adoption {
    type: number
    label: "% Organizations with good adoption"
    sql: ${count_organizations_with_good_adoption} / nullif(${count_organizations}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with good feature adoption out of all organizations. Use good_adoption_level parameter to control the threshold."
  }



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
