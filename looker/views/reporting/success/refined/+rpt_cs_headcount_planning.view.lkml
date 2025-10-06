include: "../base/rpt_cs_headcount_planning.view.lkml"

view: +rpt_cs_headcount_planning {

##################
#---PARAMETERS---#
##################

#{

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
    description: "Select an option for what the count organization total calculation should be based on."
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

  parameter: ramping_up_exclusion_parameter {
    type: unquoted
    allowed_value: {
      label: "Ramping-Up Excluded"
      value: "ramping_up_excluded"
    }
    allowed_value: {
      label: "Ramping-Up Included"
      value: "ramping_up_included"
    }
    default_value: "ramping_up_excluded"
    description: "Select an option for the headcount calculations (excluding or including 'ramping-up' CSMs)."
  }

  parameter: long_term_pto_exclusion_parameter {
    type: unquoted
    allowed_value: {
      label: "Long-Term PTO Excluded"
      value: "long_term_pto_excluded"
    }
    allowed_value: {
      label: "Long-Term PTO Included"
      value: "long_term_pto_included"
    }
    default_value: "long_term_pto_excluded"
    description: "Select an option for the headcount calculations (excluding or including CSMs in long-term PTO - 30 days or longer)."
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

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: count_organizations {
    group_label: "Numeric Dimensions"
    label: "Count Organizations"
    description: "Count of organizations on the Reporting Date."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_organizations_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_organizations_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_scale_organizations {
    group_label: "Numeric Dimensions"
    label: "Count Scale Organizations"
    description: "Count of Scale organizations on the Reporting Date."
    sql: ifnull(${count_organizations_}, 0) - ifnull(${count_organizations_excluding_scale_}, 0);;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms {
    group_label: "Numeric Dimensions"
    label: "Count CSMs"
    description: "Count of CSMs on the Reporting Date."
    sql:
      {% if
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
          ifnull(${count_csms_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
          ifnull(${count_csms_excluding_ramping_up_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
          ifnull(${count_csms_excluding_long_term_pto_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
          ifnull(${count_csms_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: max_logos_per_csm {
    group_label: "Numeric Dimensions"
    label: "Max Logos Per CSM"
    description: "Maximum number of organizations per CSM, taking into account their region, CSM segment and the CSM Capacity parameter."
    sql:
      {% if csm_capacity_parameter._parameter_value == '100perc_capacity' %}
        ifnull(${max_logos_per_csm_}, 0)
      {% elsif csm_capacity_parameter._parameter_value == '80perc_capacity' %}
        ifnull(${max_logos_per_csm_80perc_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: max_logos_total_ {
    group_label: "Numeric Dimensions"
    label: "Max Logos Total"
    description: "Maximum number of logos across all CSMs."
    sql:
      {% if
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
          ifnull(${max_logos_total_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
          ifnull(${max_logos_total_excluding_ramping_up_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
          ifnull(${max_logos_total_excluding_long_term_pto_}, 0)
      {% elsif
        ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
          ifnull(${max_logos_total__}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_organizations_product_weight {
    group_label: "Numeric Dimensions"
    label: "Count Organizations w/ Product Weight"
    description: "Weighted sum of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_organizations_product_weight_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_organizations_product_weight_}, 0)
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

  dimension: count_csms_over_capacity_org_count {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org. Count)"
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos). Dynamic based on the CSM Capacity parameter."
    sql:
      {% if
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_excluding_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_over_capacity_org_count_80perc_excluding_long_term_pto_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_nearing_capacity_org_count {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Nearing-Capacity (Org. Count)"
    description: "Count of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos). Dynamic based on the CSM Capacity parameter."
    sql:
      {% if
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_excluding_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_nearing_capacity_org_count_80perc_excluding_long_term_pto_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_under_capacity_org_count {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Under-Capacity (Org. Count)"
    description: "Count of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos). Dynamic based on the CSM Capacity parameter."
    sql:
      {% if
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_scale_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_ramping_up_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_scale_and_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_excluded'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_included'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_ramping_up_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '100perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_excluding_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_excluded'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_scale_and_long_term_pto_}, 0)
      {% elsif
        scale_exclusion_parameter._parameter_value == 'scale_included'
        and csm_capacity_parameter._parameter_value == '80perc_capacity'
        and ramping_up_exclusion_parameter._parameter_value == 'ramping_up_included'
        and long_term_pto_exclusion_parameter._parameter_value == 'long_term_pto_excluded'
      %}
        ifnull(${count_csms_under_capacity_org_count_80perc_excluding_long_term_pto_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_over_capacity_org_count_product_weight {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org. Count w/ Product Weight)"
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with product weights) in their BoB (Organization Count Product Weight > Max Logos)."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_csms_over_capacity_org_count_product_weight_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_csms_over_capacity_org_count_product_weight_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_over_capacity_org_count_segment_weight {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Org. Count w/ Segment Weight)"
    description: "Count of CSMs that are considered 'over-capacity' based on the number of organizations (with segment weights) in their BoB (Organization Count ENT L1 * ENT L1 Weight + Organization Count ENT L2 * ENT L2 Weight + (...) > 1)."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_csms_over_capacity_org_count_segment_weight_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_csms_over_capacity_org_count_segment_weight_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_over_capacity_arr {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (ARR)"
    description: "Count of CSMs that are considered 'over-capacity' based on the ARR of their BoB (CSM Book Size USD > Ideal Book Size USD)."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_csms_over_capacity_arr_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_csms_over_capacity_arr_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: count_csms_over_capacity_worst_perspective {
    group_label: "Numeric Dimensions"
    label: "Count CSMs Over-Capacity (Worst Perspective)"
    description: "Count of CSMs that are considered 'over-capacity' based on their 'worst perspective' workload (highest workload across: Workload based on Organization Count, Workload based on Organization Count with Product Weight, Workload based on Organization Count with Segment Weight, Workload based on ARR)."
    sql:
      {% if scale_exclusion_parameter._parameter_value == 'scale_excluded' %}
        ifnull(${count_csms_over_capacity_worst_perspective_excluding_scale_}, 0)
      {% elsif scale_exclusion_parameter._parameter_value == 'scale_included' %}
        ifnull(${count_csms_over_capacity_worst_perspective_}, 0)
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  dimension: dynamic_count_organizations_delta_ {
    group_label: "Numeric Dimensions"
    label: "Dynamic Count Organizations Delta"
    description: "Difference between the maximum number of total logos and the count of organizations based on the selected parameter."
    sql: ${max_logos_total_} - ${dynamic_count_organizations};;
    type: number
    value_format_name: decimal_0
  }

  dimension: dynamic_headcount_delta_ {
    group_label: "Numeric Dimensions"
    label: "Dynamic Headcount Delta"
    description: "Difference between available headcount and required headcount, taking into account the maximum number of logos based on the CSM Capacity parameter and the count of organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_delta_} / nullif(${max_logos_per_csm}, 0) ;;
    type: number
    value_format_name: decimal_1
  }

#}

##################
#----MEASURES----#
##################

#{

  ###---GENERAL---###
  measure: count_csms_total {
    group_label: "General Metrics"
    label: "Count Total CSMs"
    description: "Count of total CSMs on the Reporting Date."
    sql: ${count_csms} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_organizations_total {
    group_label: "General Metrics"
    label: "Count Total Organizations"
    description: "Count of total organizations on the Reporting Date."
    sql: ${count_organizations} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_organizations_product_weight_total {
    group_label: "General Metrics"
    label: "Count Total Organizations w/ Product Weight"
    description: "Count of total organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
    * PEO: 1.50
    * GP: 1.50
    * USP: 1.25
    * EOR: 1.00
    * IC: 0.50
    * (Other): 0.25"
    sql: ${count_organizations_product_weight} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: dynamic_count_organizations_total {
    group_label: "General Metrics"
    label: "Dynamic Count Total Organizations"
    description: "Count of total organizations based on the selected parameter."
    sql:
      {% if count_organizations_total_calculation_parameter._parameter_value == 'count_organizations' %}
        ${count_organizations_total}
      {% elsif count_organizations_total_calculation_parameter._parameter_value == 'count_organizations_product_weight' %}
        ${count_organizations_product_weight_total}
      {% endif %}
    ;;
    type: number
    value_format_name: decimal_0
  }

  measure: count_scale_organizations_total {
    group_label: "General Metrics"
    label: "Count Total Scale Organizations"
    description: "Count of total Scale organizations on the Reporting Date."
    sql: ${count_scale_organizations} ;;
    type: sum
    value_format_name: decimal_0
  }

  ###---WORKLOAD---###
  measure: dynamic_count_organizations_delta {
    group_label: "Workload Metrics"
    label: "Dynamic Count Organizations Delta"
    description: "Difference between the maximum number of total logos and the count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_delta_};;
    type: sum
    value_format_name: decimal_0
  }

  measure: max_logos_per_csm_avg {
    group_label: "Workload Metrics"
    label: "Max Logos per CSM"
    description: "Average maximum number of logos per CSM, taking into account their region, CSM segment and the CSM Capacity parameter."
    sql: ${max_logos_per_csm} ;;
    type: average
    value_format_name: decimal_0
  }

  measure: max_logos_total {
    group_label: "Workload Metrics"
    label: "Max Logos Total"
    description: "Maximum number of logos across all CSMs."
    sql: ${max_logos_total_} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_csms_over_capacity_org_count_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Over-Capacity (Org. Count)"
    description: "Count of total CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos)."
    sql: ${count_csms_over_capacity_org_count} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_over_capacity_org_count {
    group_label: "Workload Metrics"
    label: "% Total CSMs Over-Capacity (Org. Count)"
    description: "Percentage of CSMs that are considered 'over-capacity' based on the number of organizations in their BoB (Organization Count > Max Logos). Dynamic based on the CSM Capacity parameter."
    sql: ${count_csms_over_capacity_org_count_total} / ${count_csms_total} ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_nearing_capacity_org_count_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Nearing-Capacity (Org. Count)"
    description: "Count of total CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos)."
    sql: ${count_csms_nearing_capacity_org_count} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_nearing_capacity_org_count {
    group_label: "Workload Metrics"
    label: "% CSMs Nearing-Capacity (Org. Count)"
    description: "Percentage of CSMs that are considered 'nearing-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos). Dynamic based on the CSM Capacity parameter."
    sql: ${count_csms_nearing_capacity_org_count_total} / ${count_csms_total} ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_under_capacity_org_count_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Under-Capacity (Org. Count)"
    description: "Count of total CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count between 80% and 100% of Max Logos)."
    sql: ${count_csms_under_capacity_org_count} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_under_capacity_org_count {
    group_label: "Workload Metrics"
    label: "% CSMs Under-Capacity (Org. Count)"
    description: "Percentage of CSMs that are considered 'under-capacity' based on the number of organizations in their BoB (Organization Count below 80% of Max Logos). Dynamic based on the CSM Capacity parameter."
    sql: ${count_csms_under_capacity_org_count_total} / ${count_csms_total} ;;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_over_capacity_org_count_product_weight_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Over-Capacity (Org. Count w/ Product Weight)"
    description: "Count of total CSMs that are considered 'over-capacity' based on the number of organizations (with product weights) in their BoB (Organization Count Product Weight > Max Logos)."
    sql: ${count_csms_over_capacity_org_count_product_weight} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_over_capacity_org_count_product_weight {
    group_label: "Workload Metrics"
    label: "% CSMs Over-Capacity (Org. Count w/ Product Weight)"
    description: "Percentage of total CSMs that are considered 'over-capacity' based on the number of organizations (with product weights) in their BoB (Organization Count Product Weight > Max Logos)."
    sql: ${count_csms_over_capacity_org_count_product_weight_total} / nullif(${count_csms_total}, 0);;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_over_capacity_org_count_segment_weight_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Over-Capacity (Org. Count w/ Segment Weight)"
    description: "Count of total CSMs that are considered 'over-capacity' based on the number of organizations (with segment weights) in their BoB (Organization Count ENT L1 * ENT L1 Weight + Organization Count ENT L2 * ENT L2 Weight + (...) > 1)."
    sql: ${count_csms_over_capacity_org_count_segment_weight} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_over_capacity_org_count_segment_weight {
    group_label: "Workload Metrics"
    label: "% CSMs Over-Capacity (Org. Count w/ Segment Weight)"
    description: "Percentage of total CSMs that are considered 'over-capacity' based on the number of organizations (with segment weights) in their BoB (Organization Count ENT L1 * ENT L1 Weight + Organization Count ENT L2 * ENT L2 Weight + (...) > 1)."
    sql: ${count_csms_over_capacity_org_count_segment_weight_total} / nullif(${count_csms_total}, 0);;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_over_capacity_arr_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Over-Capacity (ARR)"
    description: "Count of total CSMs that are considered 'over-capacity' based on the ARR of their BoB (CSM Book Size USD > Ideal Book Size USD)."
    sql: ${count_csms_over_capacity_arr} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_over_capacity_arr {
    group_label: "Workload Metrics"
    label: "% CSMs Over-Capacity (ARR)"
    description: "Percentage of total CSMs that are considered 'over-capacity' based on the ARR of their BoB (CSM Book Size USD > Ideal Book Size USD)."
    sql: ${count_csms_over_capacity_arr_total} / nullif(${count_csms_total}, 0);;
    type: number
    value_format_name: percent_0
  }

  measure: count_csms_over_capacity_worst_perspective_total {
    group_label: "Workload Metrics"
    label: "Count Total CSMs Over-Capacity (Worst Perspective)"
    description: "Count of total CSMs that are considered 'over-capacity' based on their 'worst perspective' workload (highest workload across: Workload based on Organization Count, Workload based on Organization Count with Product Weight, Workload based on Organization Count with Segment Weight, Workload based on ARR)."
    sql: ${count_csms_over_capacity_worst_perspective} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: perc_csms_over_capacity_worst_perspective {
    group_label: "Workload Metrics"
    label: "% CSMs Over-Capacity (Worst Perspective)"
    description: "Percentage of total CSMs that are considered 'over-capacity' based on their 'worst perspective' workload (highest workload across: Workload based on Organization Count, Workload based on Organization Count with Product Weight, Workload based on Organization Count with Segment Weight, Workload based on ARR)."
    sql: ${count_csms_over_capacity_worst_perspective_total} / nullif(${count_csms_total}, 0);;
    type: number
    value_format_name: percent_0
  }

  measure: dynamic_used_team_capacity {
    group_label: "Workload Metrics"
    label: "Dynamic Used Team Capacity"
    description: "Percentage of Max Logos that is already being 'used', taking into account the count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_total} / nullif(${max_logos_total}, 0) ;;
    type: number
    value_format_name: percent_0
  }

  ###---HEADCOUNT---###
  measure: dynamic_headcount_needed {
    group_label: "Headcount Metrics"
    label: "Dynamic Headcount Needed"
    description: "Total number of CSMs needed, taking into account the count of total organizations based on the selected parameter."
    sql: ${dynamic_count_organizations_total} / nullif(${max_logos_per_csm}, 0) ;;
    type: number
    value_format_name: decimal_1
  }

  measure: dynamic_headcount_delta {
    group_label: "Headcount Metrics"
    label: "Dynamic Headcount Delta"
    description: "Difference between available headcount and required headcount, taking into account the maximum number of logos and the count of total organizations based on the selected parameter."
    sql: ${dynamic_headcount_delta_};;
    type: sum
    value_format_name: decimal_1
  }

#}

}
