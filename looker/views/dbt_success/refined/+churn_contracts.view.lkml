include: "/looker/views/dbt_success/base/churn_contracts.view.lkml"

view: +churn_contracts {
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Complex Calculations
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

# Contract Level Churn and Retention Measures
  measure: contracts_retention {
    label: "% Contracts Retention"
    type:  number
    value_format_name: percent_2
    sql: ${churn_contracts.count_contracts_retained} / nullif(${churn_contracts.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Retained Organization Details"  url: "{{ organization_contract_details._link }}&sorts=churn_contracts.count_contracts_retained+desc"}
    link: {label: "Retained Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
  }

  measure: contracts_churn {
    label: "% Contracts Churn"
    type:  number
    value_format_name: percent_2
    sql: ${churn_contracts.count_contracts_no_payment} / nullif(${churn_contracts.count_contracts_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Churn Organization Details"  url: "{{ organization_contract_details._link }}&sorts=churn_contracts.count_contracts_no_payment+desc"}
    link: {label: "Churn Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\"&sorts=churn_contracts.count_contracts_no_payment+desc"}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ contracts_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&pivots=churn_contracts.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: contracts_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, count_contracts_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: mrr_retention {
    label: "% MRR Retention"
    type:  number
    value_format_name: percent_2
    sql: ${churn_contracts.sum_mrr_retained} / nullif(${churn_contracts.sum_mrr_expected},0)   ;;
    # drill_fields: [organization_monthly_MRR_details*]
    link: {label: "Retained Organization Details"  url: "{{ organization_MRR_details._link }}&sorts=churn_contracts.sum_mrr_retained+desc"}
    link: {label: "Retained Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]<>\"no payment\""}
  }

  measure: mrr_churn {
    label: "% MRR Churn"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_contracts.sum_mrr_no_payment} / nullif(${churn_contracts.sum_mrr_expected},0)   ;;
    link: {label: "Churn Organization Details"  url: "{{ organization_MRR_details._link }}&sorts=churn_contracts.sum_mrr_no_payment+asc"}
    link: {label: "Churn Contract Details"      url: "{{ contract_MRR_details._link }}&f[churn_contracts.contract_activity_type]=\"no payment\"&sorts=churn_contracts.sum_mrr_no_payment+asc"}
    link: {
      label: "Churn by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ mrr_no_payment_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&pivots=churn_contracts.is_contract_completed&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: mrr_no_payment_by_contract_type_group {
    drill_fields: [contract_type_group, is_contract_completed, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: net_revenue_retention {
    label: "% Net Revenue Retention"
    type:  number
    value_format_name: percent_2
    sql:
    (${churn_contracts.sum_mrr_expected} + ${churn_contracts.sum_mrr_upsell} + ${churn_contracts.sum_mrr_price_up} + ${churn_contracts.sum_mrr_price_down} + ${churn_contracts.sum_mrr_flat} + ${churn_contracts.sum_mrr_no_payment} + ${churn_contracts.sum_mrr_at_risk})
    / nullif(${churn_contracts.sum_mrr_expected},0);;
    link: {label: "Organization Details"  url: "{{ organization_MRR_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_MRR_details._link }}"}
    link: {
      label: "NRR by Contract Type Group"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\", \"show_value_labels\" : true}' %}
      {{ nrr_by_contract_type_group._link }}&vis_config={{ vis_config | encode_uri }}&sorts=churn_contracts.contract_type_group+desc&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: nrr_by_contract_type_group {
    drill_fields: [contract_type_group, sum_mrr_upsell, sum_mrr_price_up, sum_mrr_flat, sum_mrr_price_down, sum_mrr_at_risk, sum_mrr_no_payment]
    hidden:yes
    sql: 1=1 ;;
  }

  # organization Level Churn and Retention Measures
  measure: logo_retention {
    label: "% Logo Retention"
    type:  number
    value_format_name: percent_2
    sql: ${churn_contracts.count_orgs_retained} / nullif(${churn_contracts.count_orgs_expected},0)   ;;
    link: {label: "Churn Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]<>\"churn\"&sorts=churn_contracts.sum_mrr_retained+desc"}
  }

  measure: logo_churn {
    label: "% Logo Churn"
    type:  number
    value_format_name: percent_2
    sql: ${churn_contracts.count_orgs_churned} / nullif(${churn_contracts.count_orgs_expected},0)   ;;
    link: {label: "Churn Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_contracts.organization_activity_type]=\"churn\"&sorts=churn_contracts.sum_mrr_no_payment+asc"}
    link: {
      label: "Churn by CS Tier"
      url: "
      {% assign vis_config = '{\"type\": \"looker_column\", \"stacking\" : \"normal\"}' %}
      {{ orgs_churn_by_cs_tier._link }}&vis_config={{ vis_config | encode_uri }}&sorts=dim_organization.csm_tier+desc&toggle=dat,pik,vis&limit=20"
    }
  }

  measure: orgs_churn_by_cs_tier {
    drill_fields: [dim_organization.csm_tier, count_orgs_churned]
    hidden:yes
    sql: 1=1 ;;
  }

# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Parameters
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  parameter: grouping {
    group_label: "Parameters"
    type: unquoted
    allowed_value: {label: "Aggregate" value: "none"}
    allowed_value: {label: "CS Tier" value: "cs_tier"}
    allowed_value: {label: "Company Segment" value: "org_segment"}
    allowed_value: {label: "Company Size" value: "org_size"}
    allowed_value: {label: "CSM" value: "csm"}
    allowed_value: {label: "Contract Type" value: "contract_type"}
    allowed_value: {label: "Contract Type Group" value: "contract_type_group"}
  }

  parameter: date_grouping {
    group_label: "Parameters"
    type: unquoted
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }


# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------
# Dynamic Fields
# ------------------------------------------------------------------------------------------
# ------------------------------------------------------------------------------------------

  dimension: dynamic_date_field{
    group_label: "Dynamic Fields"
    label_from_parameter: date_grouping
    sql:
          {% if date_grouping._parameter_value == 'month' %}
            ${analysed_month_month}
          {% elsif date_grouping._parameter_value == 'quarter' %}
            ${analysed_month_quarter}
          {% elsif date_grouping._parameter_value == 'year' %}
            ${analysed_month_year}
          {% else %}
            ${analysed_month_month}
          {% endif %} ;;
  }

  dimension: dynamic_grouping {
    group_label: "Dynamic Fields"
    label_from_parameter: grouping
    sql:
          {% if grouping._parameter_value == 'contract_type_group' %}
            ${contract_type_group}
          {% elsif grouping._parameter_value == 'contract_type' %}
            ${contract_type}
          {% elsif grouping._parameter_value == 'org_segment' %}
            ${dim_organization.company_segment}
          {% elsif grouping._parameter_value == 'org_size' %}
            ${dim_organization.company_size}
          {% elsif grouping._parameter_value == 'cs_tier' %}
            ${dim_organization.csm_tier}
          {% elsif grouping._parameter_value == 'none' %}
            'Aggregate'
          {% else %}
            NULL
          {% endif %} ;;
  }






}
