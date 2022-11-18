# view: churn_organizations_fixed {
#   derived_table: {
#     explore_source: churn_contracts {
#       column: organization_id {}
#       column: min_analysed_month {}
#       column: count {}
#       bind_filters: {
#         to_field: churn_contracts.contract_type_group
#         from_field: churn_organizations_fixed.contract_type_group_filter
#       # bind_all_filters: yes
#       }
#     }
#   }


# # =============================
# # filter for binding to contract source
#   dimension: contract_type_group_filter {
#     description: "This field is used to filter out contract types, and recalculate organization level activity after the filter is applied."
#     label: "Contract Type Group Exclusion"
#     group_label: "Experimental Filters"
#     type: string
#     sql: ${churn_contracts.contract_type_group} ;;
#   }


# # ============================================
# # Hidden Fields
#   dimension: organization_id {
#     description: ""
#     hidden: yes
#     type: number
#   }

#   dimension: min_analysed_month {
#     description: ""
#     hidden: yes
#     type: date
#   }


# # ============================================
# # Organization Dimensions
#   dimension: org_first_month {
#     label: "Org First Month"
#     group_label: "Organization Dimensions"
#     description: ""
#     type: date
#     sql: ${min_analysed_month} ;;
#   }

# }
