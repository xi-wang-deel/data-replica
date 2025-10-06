include: "../base/cs_workforce_management.view.lkml"

view: +cs_workforce_management {

##################
#---PARAMETERS---#
##################

#{
  parameter: workload_calculation_parameter {
    type: unquoted
    allowed_value: {
      label: "Organization Count"
      value: "organization_count"
    }
    allowed_value: {
      label: "Organization Count w/ Product Weight"
      value: "organization_count_product_weight"
    }
    allowed_value: {
      label: "Organization Count w/ Segment Weight"
      value: "organization_count_segment_weight"
    }
    allowed_value: {
      label: "ARR"
      value: "arr"
    }
    allowed_value: {
      label: "Worst Perspective (Highest)"
      value: "worst_perspective"
    }
    default_value: "organization_count"
    description: "Select an option for what the workload calculation should be based on."
  }

  parameter: count_organizations_total_calculation_parameter {
    type: unquoted
    allowed_value: {
      label: "Count Organizations"
      value: "count_organizations"
    }
    allowed_value: {
      label: "Count Organizations w/ Product Weight"
      value: "count_organizations_product_weight"
    }
    default_value: "count_organizations"
    description: "Select an option for what the Count Organizations total calculation should be based on."
  }

  parameter: scale_exclusion_parameter {
    type: unquoted
    allowed_value: {
      label: "Scale Excluded"
      value: "scale_excluded"
    }
    allowed_value: {
      label: "Scale Included"
      value: "scale_included"
    }
    default_value: "scale_included"
    description: "Select an option for the workload calculations (excluding or including clients in the Scale segment)."
  }

  parameter: csm_capacity_parameter {
    type: unquoted
    allowed_value: {
      label: "100% Capacity"
      value: "100perc_capacity"
    }
    allowed_value: {
      label: "80% Capacity"
      value: "80perc_capacity"
    }
    default_value: "100perc_capacity"
    description: "Select an option for the headcount calculations (assuming each CSM can manage 100% of their max logos or 80%)."
  }

#}

##################
#------SETS------#
##################

#{
  set: workload_detail {
    fields: [
      cs_workforce_management.csm_manager_name,
      cs_workforce_management.csm_name,
      cs_workforce_management.csm_region_final,
      cs_workforce_management.csm_sub_region_final,
      cs_workforce_management.csm_client_csm_segment_final,
      cs_workforce_management.count_organizations,
      cs_workforce_management.count_organizations_product_weight,
      cs_workforce_management.max_logos,
      cs_workforce_management.csm_book_size_usd,
      cs_workforce_management.workload_org_count,
      cs_workforce_management.workload_org_count_product_weight,
      cs_workforce_management.workload_org_count_segment_weight,
      cs_workforce_management.workload_arr,
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: count_organizations {
    group_label: "Numeric Dimensions"
    label: "Count Organizations"
    description: "Number of organizations managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_product_weight {
    group_label: "Numeric Dimensions"
    label: "Count Organizations w/ Product Weight"
    description: "Count of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_product_weight_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_product_weight_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: dynamic_count_organizations {
    group_label: "Numeric Dimensions"
    label: "Dynamic Count Organizations"
    description: "Count of organizations based on the selected parameter."
    sql:
    {% if count_organizations_total_calculation_parameter._parameter_value == 'count_organizations' %}
    ${count_organizations}
    {% elsif count_organizations_total_calculation_parameter._parameter_value == 'count_organizations_product_weight' %}
    ${count_organizations_product_weight}
    {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_entl1 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (ENT L1)"
    description: "Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_entl1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_entl1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_entl2 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (ENT L2)"
    description: "Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_entl2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_entl2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_entl3 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (ENT L3)"
    description: "Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_entl3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_entl3_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_mml1 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (MM L1)"
    description: "Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_mml1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_mml1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_mml2 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (MM L2)"
    description: "Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_mml2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_mml2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_mml3 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (MM L3)"
    description: "Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_mml3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_mml3_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_smbl1 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (SMB L1)"
    description: "Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_smbl1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_smbl1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_smbl2 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (SMB L2)"
    description: "Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_smbl2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_smbl2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_smbl3 {
    group_label: "Numeric Dimensions"
    label: "Count Organizations (SMB L3)"
    description: "Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${count_organizations_smbl3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${count_organizations_smbl3_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: max_logos {
    group_label: "Numeric Dimensions"
    label: "Max Logos"
    description: "Maximum number of organizations per CSM, taking into account their region, CSM segment and the CSM Capacity parameter."
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${max_logos_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${max_logos_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: segment_weight {
    group_label: "Numeric Dimensions"
    label: "Segment Weight"
    description: "Organization weight within a CSM's portfolio, based on their maximum number of organizations, taking into account their region, CSM segment and CSM Capacity Parameter (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio)."
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${segment_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${segment_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: entl1_weight {
    group_label: "Numeric Dimensions"
    label: "ENT L1 Weight"
    description: "BoB weight of an organization in the 'ENT L1' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${entl1_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${entl1_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: entl2_weight {
    group_label: "Numeric Dimensions"
    label: "ENT L2 Weight"
    description: "BoB weight of an organization in the 'ENT L2' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${entl2_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${entl2_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: entl3_weight {
    group_label: "Numeric Dimensions"
    label: "ENT L3 Weight"
    description: "BoB weight of an organization in the 'ENT L3' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${entl3_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${entl3_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: mml1_weight {
    group_label: "Numeric Dimensions"
    label: "MM L1 Weight"
    description: "BoB weight of an organization in the 'MM L1' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${mml1_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${mml1_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: mml2_weight {
    group_label: "Numeric Dimensions"
    label: "MM L2 Weight"
    description: "BoB weight of an organization in the 'MM L2' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${mml2_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${mml2_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: mml3_weight {
    group_label: "Numeric Dimensions"
    label: "MM L3 Weight"
    description: "BoB weight of an organization in the 'MM L3' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${mml3_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${mml3_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: smbl1_weight {
    group_label: "Numeric Dimensions"
    label: "SMB L1 Weight"
    description: "BoB weight of an organization in the 'SMB L1' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${smbl1_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${smbl1_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: smbl2_weight {
    group_label: "Numeric Dimensions"
    label: "SMB L2 Weight"
    description: "BoB weight of an organization in the 'SMB L2' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${smbl2_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${smbl2_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: smbl3_weight {
    group_label: "Numeric Dimensions"
    label: "SMB L3 Weight"
    description: "BoB weight of an organization in the 'SMB L3' segment, based on the CSM Capacity parameter"
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ${smbl3_weight_}
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ${smbl3_weight_80perc_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: csm_book_size_usd {
    group_label: "Numeric Dimensions"
    label: "CSM Book Size USD"
    description: "ARR in USD of the organizations managed by the CSM."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${csm_book_size_usd_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${csm_book_size_usd_}
      {% endif %}
    ;;
    type: number
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
  }

  dimension: dynamic_count_organizations_delta_ {
    group_label: "Numeric Dimensions"
    label: "Dynamic Count Organizations Delta"
    description: "Difference between the maximum number of logos and the count of total organizations based on the selected parameter."
    sql: ${max_logos} - ${dynamic_count_organizations} ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: dynamic_headcount_delta_ {
    group_label: "Numeric Dimensions"
    label: "Dynamic Headcount Delta"
    description: "Difference between available headcount and required headcount, taking into account the maximum number of logos based on the CSM Capacity parameter and the Count Organizations total based on the selected parameter."
    sql: ${dynamic_count_organizations_delta_} / nullif(${max_logos}, 0) ;;
    type: number
    value_format_name: decimal_1
  }

#}

##################
#----MEASURES----#
##################

#{

  #---GENERAL METRICS---#
  measure: count_distinct_csms {
    group_label: "General Metrics"
    label: "Count Distinct CSMs"
    description: "Count of distinct CSMs."
    sql: ${csm_id};;
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: count_organizations_total {
    group_label: "General Metrics"
    label: "Count Organizations Total"
    description: "Number of total organizations managed at the Reporting Month."
    sql: ${count_organizations} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: count_organizations_product_weight_total {
    group_label: "General Metrics"
    label: "Count Organizations w/ Product Weight Total"
    description: "Weighted sum of total organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    sql: ${count_organizations_product_weight} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_count_organizations_total {
    group_label: "General Metrics"
    label: "Dynamic Count Organizations Total"
    description: "Count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations};;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }
  #---------------------#

  #---HEADCOUNT METRICS---#
  measure: dynamic_headcount_delta {
    group_label: "Headcount Metrics"
    label: "Dynamic Headcount Delta"
    description: "Difference between available headcount and required headcount, taking into account the maximum number of logos and the Count Organizations total based on the selected parameter."
    sql: ${dynamic_headcount_delta_};;
    type: sum
    value_format_name: decimal_1
    drill_fields: [workload_detail*]
  }
  #-----------------------#

  #---REVENUE METRICS---#
  measure: ideal_book_size_usd_total {
    group_label: "Revenue Metrics"
    label: "Ideal Book Size USD Total"
    description: "Total ideal book size (ARR in USD) for a well-balanced workload based on the CSMs' region and CSM segment."
    sql: ${ideal_book_size_usd} ;;
    type: sum
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    drill_fields: [workload_detail*]
  }

  measure: sum_arr {
    group_label: "Revenue Metrics"
    label: "Sum of ARR"
    description: "Sum of ARR."
    sql: ${csm_book_size_usd};;
    type: sum
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    drill_fields: [workload_detail*]
  }

  measure: sum_arr_delta {
    group_label: "Revenue Metrics"
    label: "Sum ARR Delta"
    description: "Difference between the total ideal book size (ARR in USD) and the sum of ARR."
    sql: ${ideal_book_size_usd_total} - ${sum_arr} ;;
    type: number
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    drill_fields: [workload_detail*]
  }

  measure: avg_arr {
    group_label: "Revenue Metrics"
    label: "AVG ARR"
    description: "Average ARR."
    sql: ${csm_book_size_usd};;
    type: average
    value_format: "[>=1000000000]$#,##0.0,,,'B';[>=1000000]$#,##0.0,,\"M\";[>=1000]$#,##0.0,\"K\";$#"
    drill_fields: [workload_detail*]
  }
  #---------------------#

  #---WORKLOAD METRICS---#
  measure: avg_max_logos {
    group_label: "Workload Metrics"
    label: "AVG Max Logos"
    description: "Maximum number of organizations, taking into account the CSMs' region and CSM segment - to be used in Headcount Metrics only."
    sql: ${max_logos} ;;
    type: average
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
    hidden: yes
  }

  measure: max_logos_total {
    group_label: "Workload Metrics"
    label: "Max Logos Total"
    description: "Maximum number of organizations, taking into account the CSMs' region and CSM segment."
    sql: ${max_logos} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count {
    group_label: "Workload Metrics"
    label: "Workload (Org Count)"
    description: "CSM workload based on their region, segment and number of organizations managed."
    sql: ${count_organizations_total} / nullif(${max_logos_total}, 0);;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count_product_weight {
    group_label: "Workload Metrics"
    label: "Workload (Org Count w/ Product Weight)"
    description: "CSM workload based on the region, segment, number of organizations managed and the type of products contracted."
    sql: ${count_organizations_product_weight_total} / nullif(${max_logos_total}, 0);;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count_segment_weight {
    group_label: "Workload Metrics"
    label: "Workload (Org Count w/ Segment Weight)"
    description: "CSM workload based on the region, segment, number of organizations managed and their segment."
    sql:
      ${count_organizations_entl1} * ${entl1_weight}
      + ${count_organizations_entl2} * ${entl2_weight}
      + ${count_organizations_entl3} * ${entl3_weight}
      + ${count_organizations_mml1} * ${mml1_weight}
      + ${count_organizations_mml2} * ${mml2_weight}
      + ${count_organizations_mml3} * ${mml3_weight}
      + ${count_organizations_smbl1} * ${smbl1_weight}
      + ${count_organizations_smbl2} * ${smbl2_weight}
      + ${count_organizations_smbl3} * ${smbl3_weight}
    ;;
    type: average
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_arr {
    group_label: "Workload Metrics"
    label: "Workload (ARR vs Ideal Book Size)"
    description: "CSM workload based on the region, segment and book size (ARR in USD) - comparing against the Ideal Book Size."
    sql: ${csm_book_size_usd} / nullif(${ideal_book_size_usd},0);;
    type: average
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_worst_perspective {
    group_label: "Workload Metrics"
    label: "Workload (Worst Perspective)"
    description: "Highest workload out of Workload (Org Count), Workload (Org Count w/ Product Weight), Workload (Org Count w/ Segment Weight) and Workload (ARR - Ideal Book Size)"
    sql: greatest(${workload_org_count}, ${workload_org_count_product_weight}, ${workload_org_count_segment_weight}, ${workload_arr});;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_workload {
    group_label: "Workload Metrics"
    label: "Dynamic Workload"
    description: "Workload based on the selected parameter."
    sql:
      {% if workload_calculation_parameter._parameter_value == 'organization_count' %}
        ${workload_org_count}
      {% elsif workload_calculation_parameter._parameter_value == 'organization_count_product_weight' %}
        ${workload_org_count_product_weight}
      {% elsif workload_calculation_parameter._parameter_value == 'organization_count_segment_weight' %}
        ${workload_org_count_segment_weight}
      {% elsif workload_calculation_parameter._parameter_value == 'arr' %}
        ${workload_arr}
      {% elsif workload_calculation_parameter._parameter_value == 'worst_perspective' %}
        ${workload_worst_perspective}
      {% endif %}
    ;;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_count_organizations_delta {
    group_label: "Workload Metrics"
    label: "Dynamic Count Organizations Delta"
    description: "Difference between the maximum number of logos and the count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_delta_};;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_used_team_capacity {
    group_label: "Workload Metrics"
    label: "Dynamic Used Team Capacity"
    description: "Percentage of Max Logos that is already being 'used', taking into account the count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_total} / nullif(${max_logos_total}, 0) ;;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }
  #----------------------#

  measure: total_minutes_called {
    group_label: "Metrics"
    type: sum
    sql: coalesce(${minutes_called}, 0) ;;
    description: "Sum of minutes spent in a gong call or meeting per day and csm."
    html:
    <a target="new"
    href="/looks/12959
    ?f[gainsight_activity_timeline.created_date]={{ _filters['cs_workforce_management.reporting_date'] | url_encode }}
    &f[dim_salesforce_user.email]={{ csm_email._value | url_encode }}"
    title="View Activities">
    {{ total_minutes_called._value }}
    </a>
    ;;
  }

  measure: total_calls {
    group_label: "Metrics"
    type: sum
    sql: coalesce(${calls}, 0) ;;
    description: "Total number of gong call or GS calls/meetings per day and csm."
    html:
    <a target="new"
    href="/looks/12959
    ?f[gainsight_activity_timeline.created_date]={{ _filters['cs_workforce_management.reporting_date'] | url_encode }}
    &f[dim_salesforce_user.email]={{ csm_email._value | url_encode }}"
    title="View Activities">
    {{ total_calls._value }}
    </a>
    ;;
  }
#}

}
