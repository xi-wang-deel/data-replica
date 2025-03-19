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
      label: "Organization Count + Product Weight"
      value: "organization_count_product_weight"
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

  parameter: arr_based_workload_parameter {
    type: unquoted
    allowed_value: {
      label: "Ideal Book Size"
      value: "ideal_book_size"
    }
    allowed_value: {
      label: "Pushing Book Size"
      value: "pushing_book_size"
    }
    allowed_value: {
      label: "Extreme Book Size"
      value: "extreme_book_size"
    }
    default_value: "ideal_book_size"
    description: "Select an option for the calculation of the ARR-based workload."
  }

  parameter: outlier_exclusion_parameter {
    type: unquoted
    allowed_value: {
      label: "Outliers Excluded"
      value: "outliers_excluded"
    }
    allowed_value: {
      label: "Outliers Included"
      value: "outliers_included"
    }
    default_value: "outliers_excluded"
    description: "Select an option for the calculation of the ARR-based workload and other ARR-related measures (excluding or including ARR-based outliers through the IQR method)."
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
      cs_workforce_management.csm_main_segment,
      cs_workforce_management.organization_count,
      cs_workforce_management.csm_book_size_usd,
      cs_workforce_management.workload_org_count,
      cs_workforce_management.workload_org_count_product_weight,
      cs_workforce_management.workload_arr,
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: selected_book_size {
    group_label: "Variables"
    label_from_parameter: arr_based_workload_parameter
    description: "Selected Book Size to be used as a reference for the ARR-based workload calculatiom."
    sql:
      {% if arr_based_workload_parameter._parameter_value == 'ideal_book_size' %}
        ${ideal_book_size_usd}
      {% elsif arr_based_workload_parameter._parameter_value == 'pushing_book_size' %}
        ${pushing_book_size_usd}
      {% elsif arr_based_workload_parameter._parameter_value == 'extreme_book_size' %}
        ${extreme_book_size_usd}
      {% endif %}
    ;;
    type: number
    value_format_name: usd_0
  }

  dimension: csm_book_size_usd_ {
    group_label: "Metrics"
    label: "CSM Book Size USD - {% if outlier_exclusion_parameter == 'outliers_excluded' %} Outliers Excluded {% else %} Outliers Included {% endif %}"
    description: "ARR in USD of the organizations managed by the CSM."
    sql:
      {% if outlier_exclusion_parameter._parameter_value == 'outliers_excluded' %}
        ${csm_book_size_usd_excluding_outliers}
      {% elsif outlier_exclusion_parameter._parameter_value == 'outliers_included' %}
        ${csm_book_size_usd}
      {% endif %}
    ;;
    type: number
    value_format_name: usd_0
  }

  dimension: organization_count_ {
    group_label: "Metrics"
    label: "Organization Count - {% parameter outlier_exclusion_parameter %}"
    description: "Number of organizations managed by the CSM at the Reporting Month."
    sql:
      {% if outlier_exclusion_parameter._parameter_value == 'outliers_excluded' %}
        ${organization_count_excluding_outliers}
      {% elsif outlier_exclusion_parameter._parameter_value == 'outliers_included' %}
        ${organization_count}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
    hidden: yes
  }
#}

##################
#----MEASURES----#
##################

#{
  measure: workload_org_count {
    label: "Workload (Org Count)"
    description: "CSM workload based on their region, segment and number of organizations managed."
    sql: ${organization_count} * ${segment_weight};;
    type: average
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: workload_org_count_product_weight {
    label: "Workload (Org Count & Product Weight)"
    description: "CSM workload based on the region, segment, number of organizations managed and the type of products contracted."
    sql: ${csm_product_factor} * ${segment_weight};;
    type: average
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: workload_arr {
    label: "Workload (ARR vs Selected Book Size)"
    description: "CSM workload based on the region, segment and book size (ARR in USD) - comparing against the Selected Book Size: Ideal (default), Pushing or Extreme."
    sql: ${csm_book_size_usd_} / nullif(${selected_book_size},0);;
    type: average
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: max_workload {
    label: "Max Workload"
    description: "Highest workload out of Workload (Org Count), Workload (Org Count & Product Weight) and Workload (ARR - Ideal Book Size)"
    sql: greatest(${workload_org_count},${workload_org_count_product_weight},${workload_arr});;
    type: number
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: dynamic_workload {
    label: "Dynamic Workload"
    description: "Workload based on the selected parameter."
    sql:
      {% if workload_calculation_parameter._parameter_value == 'organization_count' %}
        ${workload_org_count}
      {% elsif workload_calculation_parameter._parameter_value == 'organization_count_product_weight' %}
        ${workload_org_count_product_weight}
      {% elsif workload_calculation_parameter._parameter_value == 'arr' %}
        ${workload_arr}
      {% elsif workload_calculation_parameter._parameter_value == 'worst_perspective' %}
        ${max_workload}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: sum_arr {
    label: "Sum of ARR"
    description: "Sum of ARR."
    sql: ${csm_book_size_usd_};;
    type: sum
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }

  measure: avg_arr {
    label: "AVG ARR"
    description: "Average ARR."
    sql: ${csm_book_size_usd_};;
    type: average
    value_format_name: decimal_2
    drill_fields: [workload_detail*]
  }
#}

}
