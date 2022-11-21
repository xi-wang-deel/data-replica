# view: churn_organizations {
#   derived_table: {
#     explore_source: churn_contracts {
#       column: organization_id {}
#       column: churned_reason {}
#       column: churned_sub_reason {}
#       column: analysed_month_date {}
#       column: sum_mrr_at_risk {}
#       column: sum_mrr_expected {}
#       column: sum_mrr_diff {}
#       column: sum_mrr_realized {}
#       column: sum_mrr_new_inclusive {}
#       column: sum_mrr_returning {}
#       column: sum_mrr_no_payment {}
#       column: count_contracts_expected {}
#       column: count {}
#       bind_filters: {
#         to_field: churn_contracts.contract_type_group
#         from_field: churn_organizations_fixed.contract_type_group_filter
#         # bind_all_filters: yes
#       }
#     }
#   }


# # =====================================================
# # # filter for binding to contract source
# #   dimension: contract_type_group_filter {
# #     hidden: no
# #     type: string
# #     sql: ${churn_contracts.contract_type_group} ;;
# #   }


# # ============================================
# # Hidden fields
#   dimension: primary_key {
#     primary_key: yes
#     hidden: yes
#     type: string
#     sql: ${organization_id} || ${analysed_month_date} ;;
#   }

#   dimension: analysed_month_date {
#     label: "Analyzed Month"
#     hidden: yes
#     description: ""
#     type: date
#   }

#   dimension: churned_reason {
#     label: "Churned Reason"
#     group_label: "Organization Dimensions"
#     type: string
#   }

#   dimension: churned_sub_reason {
#     label: "Churned Sub Reason"
#     group_label: "Organization Dimensions"
#     type: string
#   }

# # ============================================
# # Organization Dimensions
#   dimension: organization_id {
#     label: "Organization ID"
#     group_label: "Organization Dimensions"
#     description: ""
#     type: number
#   }

#   dimension: activity_type {
#     label: "Organization Activity Type"
#     group_label: "Organization Dimensions"
#     type: string
#     hidden: no
#     sql:
#       case
#         when ${is_org_first_month} = 'yes' then 'new'
#         when ${sum_mrr_realized} = 0 and abs(${sum_mrr_at_risk}) > 0 and abs(${sum_mrr_diff}) = ${sum_mrr_expected} then 'at risk'
#         when ${sum_mrr_realized} = 0 and abs(${sum_mrr_at_risk}) = 0 and abs(${sum_mrr_no_payment}) = ${sum_mrr_expected} and ${sum_mrr_expected} > 0 then 'churn'
#         when ${sum_mrr_realized} > 0 and ${sum_mrr_returning} > 0 and ifnull(${sum_mrr_new_inclusive},0) + ${sum_mrr_returning} = ${sum_mrr_realized} then 'return after risk'
#         when ${count_contracts_expected} = 0 and ${sum_mrr_expected} = 0 and ifnull(${sum_mrr_new_inclusive},0) = ${sum_mrr_realized} and ${is_org_first_month} = 'no' then 'return after churn'
#         when ${sum_mrr_realized} = ${sum_mrr_expected} then 'flat'
#         when ${sum_mrr_realized} > ${sum_mrr_expected} then 'growth'
#         when ${sum_mrr_realized} < ${sum_mrr_expected} then 'contraction'
#       end
#     ;;
#   }

#   dimension: is_org_first_month {
#     group_label: "Organization Dimensions"
#     type: yesno
#     sql: ${churn_organizations_fixed.org_first_month} = ${analysed_month_date} ;;
#   }


# # ============================================
# # Organization Measures
#   measure: count {
#     label: "Count Organizations"
#     group_label: "Organization Measures"
#     description: ""
#     type: count
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_new {
#     label: "Count Orgs New"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "new, return after churn"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_active {
#     label: "Count Orgs Active"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "new, flat, growth, contraction, at risk, return after risk"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_flat {
#     label: "Count Orgs Flat"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "flat"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_growth {
#     label: "Count Orgs Growth"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "growth"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_contraction {
#     label: "Count Orgs Contraction"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "contraction"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_at_risk {
#     label: "Count Orgs At Risk"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "at risk"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_churn {
#     label: "Count Orgs Churn"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "churn"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_retained {
#     label: "Count Orgs Retained"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "flat, growth, contraction, at risk, return after risk"
#     }
#     drill_fields: [organization_MRR_details*]
#   }

#   measure: count_orgs_expected {
#     label: "Count Orgs Expected"
#     group_label: "Organization Measures"
#     type: count
#     filters: {
#       field: activity_type
#       value: "flat, growth, contraction, at risk, return after risk, churn"
#     }
#     drill_fields: [organization_MRR_details*]
#   }


# # ============================================
# # Organization Level Churn and Retention Measures
#   measure: logo_retention {
#     label: "% Logo Retention"
#     type:  number
#     value_format_name: percent_2
#     sql: ${count_orgs_retained} / nullif(${count_orgs_expected},0)   ;;
#     link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_organizations.activity_type]<>\"churn\""}

#   }

#   measure: logo_churn {
#     label: "% Logo Churn"
#     type:  number
#     value_format_name: percent_2
#     sql: ${count_orgs_churn} / nullif(${count_orgs_expected},0)   ;;
#     link: {label: "Organization Details"      url: "{{ organization_MRR_details._link }}&f[churn_organizations.activity_type]=\"churn\""}
#   }


# # ============================================
# # Source Table, Derived Dimensions
#   dimension: sum_mrr_at_risk {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_expected {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_diff {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_realized {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_new_inclusive {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_returning {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: sum_mrr_no_payment {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: count_contracts_expected {
#     description: ""
#     hidden: yes
#     type: number
#   }


# # ============================================

#   measure: organization_MRR_details {
#     drill_fields: [organization_MRR_details*]
#     hidden:yes
#     sql: 1=1 ;;
#   }

# # Drill Sets
#   # set: contract_details {
#   #   fields: [
#   #     churn_contracts.contract_id,
#   #     churn_contracts.contract_type_group,
#   #     churn_contracts.organization_id,
#   #     churn_contracts.is_contract_first_month,
#   #     churn_contracts.is_contract_completed_month,
#   #     churn_contracts.activity_type,
#   #     churn_contracts.analysed_month_date,
#   #     churn_contracts.mrr_expected,
#   #     churn_contracts.mrr,
#   #     churn_contracts.mrr_diff,
#   #   ]
#   # }

#   set: organization_MRR_details {
#     fields: [
#       organization_id,
#       activity_type,
#       analysed_month_date,
#       churn_contracts.sum_mrr_new,
#       churn_contracts.sum_mrr_expected,
#       churn_contracts.sum_mrr_upsell,
#       churn_contracts.sum_mrr_price_up,
#       churn_contracts.sum_mrr_flat,
#       churn_contracts.sum_mrr_price_down,
#       churn_contracts.sum_mrr_at_risk,
#       churn_contracts.sum_mrr_no_payment,
#       churn_contracts.sum_mrr_retained,
#       churn_contracts.sum_mrr_realized
#     ]
#   }

#   }
