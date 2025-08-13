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

  parameter: organization_count_total_calculation_parameter {
    type: unquoted
    allowed_value: {
      label: "Organization Count"
      value: "organization_count"
    }
    allowed_value: {
      label: "Organization Count w/ Product Weight"
      value: "organization_count_product_weight"
    }
    default_value: "organization_count"
    description: "Select an option for what the organization count total calculation should be based on."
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
      cs_workforce_management.organization_count,
      cs_workforce_management.organization_count_product_weight,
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

  dimension: organization_count {
    group_label: "Numeric Dimensions"
    label: "Organization Count"
    description: "Number of organizations managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_product_weight {
    group_label: "Numeric Dimensions"
    label: "Organization Count w/ Product Weight"
    description: "Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_product_weight_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_product_weight_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_entl1 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (ENT L1)"
    description: "Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_entl1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_entl1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_entl2 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (ENT L2)"
    description: "Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_entl2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_entl2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_entl3 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (ENT L3)"
    description: "Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_entl3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_entl3_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_mml1 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (MM L1)"
    description: "Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_mml1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_mml1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_mml2 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (MM L2)"
    description: "Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_mml2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_mml2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_mml3 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (MM L3)"
    description: "Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_mml3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_mml3_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_smbl1 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (SMB L1)"
    description: "Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_smbl1_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_smbl1_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_smbl2 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (SMB L2)"
    description: "Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_smbl2_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_smbl2_}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: organization_count_smbl3 {
    group_label: "Numeric Dimensions"
    label: "Organization Count (SMB L3)"
    description: "Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Month."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ${organization_count_smbl3_excluding_scale_}
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ${organization_count_smbl3_}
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
  #---------------------#

  #---HEADCOUNT METRICS---#
  measure: dynamic_headcount_delta {
    group_label: "Headcount Metrics"
    label: "Dynamic Headcount Delta"
    description: "Difference between available headcount and required headcount, taking into account the maximum number of logos and the organization count total based on the selected parameter."
    sql: ${dynamic_organization_count_delta} / nullif(${avg_max_logos}, 0) ;;
    type: number
    value_format_name: decimal_1
    drill_fields: [workload_detail*]
  }
  #-----------------------#

  #---ORG-COUNT METRICS---#
  measure: avg_max_logos {
    group_label: "Org-Count Metrics"
    label: "AVG Max Logos"
    description: "Maximum number of organizations, taking into account the CSMs' region and CSM segment - to be used in Headcount Metrics only."
    sql: ${max_logos} ;;
    type: average
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
    hidden: yes
  }

  measure: max_logos_total {
    group_label: "Org-Count Metrics"
    label: "Max Logos Total"
    description: "Maximum number of organizations, taking into account the CSMs' region and CSM segment."
    sql: ${max_logos} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: organization_count_total {
    group_label: "Org-Count Metrics"
    label: "Organization Count Total"
    description: "Number of total organizations managed at the Reporting Month."
    sql: ${organization_count} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: organization_count_product_weight_total {
    group_label: "Org-Count Metrics"
    label: "Organization Count w/ Product Weight Total"
    description: "Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    sql: ${organization_count_product_weight} ;;
    type: sum
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_organization_count_total {
    group_label: "Org-Count Metrics"
    label: "Dynamic Organization Count Total"
    description: "Organization count total based on the selected parameter."
    sql:
      {% if organization_count_total_calculation_parameter._parameter_value == 'organization_count' %}
        ${organization_count_total}
      {% elsif organization_count_total_calculation_parameter._parameter_value == 'organization_count_product_weight' %}
        ${organization_count_product_weight_total}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_organization_count_delta {
    group_label: "Org-Count Metrics"
    label: "Dynamic Organization Count Delta"
    description: "Difference between the maximum number of logos and the organization count total based on the selected parameter."
    sql: ${max_logos_total} - ${dynamic_organization_count_total} ;;
    type: number
    value_format_name: decimal_0
    drill_fields: [workload_detail*]
  }

  measure: dynamic_used_team_capacity {
    group_label: "Org-Count Metrics"
    label: "Dynamic Used Team Capacity"
    description: "Percentage of Max Logos that is already being 'used', taking into account the organization count total based on the selected parameter."
    sql:
      {% if organization_count_total_calculation_parameter._parameter_value == 'organization_count' %}
        ${organization_count_total}
      {% elsif organization_count_total_calculation_parameter._parameter_value == 'organization_count_product_weight' %}
        ${organization_count_product_weight_total}
      {% endif %}
      /
      nullif(${max_logos_total}, 0) ;;
    type: number
    value_format_name: percent_0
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
  measure: workload_org_count {
    group_label: "Workload Metrics"
    label: "Workload (Org Count)"
    description: "CSM workload based on their region, segment and number of organizations managed."
    sql: ${organization_count} * ${segment_weight};;
    type: average
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count_product_weight {
    group_label: "Workload Metrics"
    label: "Workload (Org Count w/ Product Weight)"
    description: "CSM workload based on the region, segment, number of organizations managed and the type of products contracted."
    sql: ${organization_count_product_weight} * ${segment_weight};;
    type: average
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count_segment_weight {
    group_label: "Workload Metrics"
    label: "Workload (Org Count w/ Segment Weight)"
    description: "CSM workload based on the region, segment, number of organizations managed and their segment."
    sql:
      ${organization_count_entl1} * ${entl1_weight}
      + ${organization_count_entl2} * ${entl2_weight}
      + ${organization_count_entl3} * ${entl3_weight}
      + ${organization_count_mml1} * ${mml1_weight}
      + ${organization_count_mml2} * ${mml2_weight}
      + ${organization_count_mml3} * ${mml3_weight}
      + ${organization_count_smbl1} * ${smbl1_weight}
      + ${organization_count_smbl2} * ${smbl2_weight}
      + ${organization_count_smbl3} * ${smbl3_weight}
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

  measure: max_workload {
    group_label: "Workload Metrics"
    label: "Max Workload"
    description: "Highest workload out of Workload (Org Count), Workload (Org Count & Product Weight) and Workload (ARR - Ideal Book Size)"
    sql: greatest(${workload_org_count}, ${workload_org_count_product_weight}, ${workload_arr});;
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
        ${max_workload}
      {% endif %}
    ;;
    type: number
    value_format_name: percent_0
    drill_fields: [workload_detail*]
  }
  #----------------------#

#}

}
