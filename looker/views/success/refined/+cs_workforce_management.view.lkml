include: "../base/cs_workforce_management.view.lkml"

view: +cs_workforce_management {

##################
#---PARAMETERS---#
##################

#{
  parameter: arr_based_workload_assuming {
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
    label: "Selected Book Size"
    description: "Selected Book Size to be used as a reference for the ARR-based workload calculatiom."
    sql:
    {% if arr_based_workload_assuming._parameter_value == 'ideal_book_size' %}
      ${ideal_book_size_usd}
    {% elsif arr_based_workload_assuming._parameter_value == 'pushing_book_size' %}
      ${pushing_book_size_usd}
    {% elsif arr_based_workload_assuming._parameter_value == 'extreme_book_size' %}
      ${extreme_book_size_usd}
    {% endif %}
    ;;
    type: number
    value_format_name: usd_0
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
    #label:
    #"Workload (ARR vs
      #{% if arr_based_workload_assuming._parameter_value == 'ideal_book_size' %}
        #Ideal Book Size
      #{% elsif arr_based_workload_assuming._parameter_value == 'pushing_book_size' %}
        #Pushing Book Size
      #{% elsif arr_based_workload_assuming._parameter_value == 'extreme_book_size' %}
        #Extreme Book Size
      #{% endif %}
    #)"
    label: "Workload (ARR vs Selected Book Size)"
    description: "CSM workload based on the region, segment and book size (ARR in USD) - comparing against the Selected Book Size: Ideal (default), Pushing or Extreme."
    sql: ${csm_book_size_usd} / nullif(${selected_book_size},0);;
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
  }
#}

}
