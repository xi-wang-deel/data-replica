# include: "../base/reconciliation_open_invoices.view.lkml"
# view: +open_invoice_reconciliation {


# ##################
# #---VIEW ADMIN---#
# ##################

# ## Owner: Janmot Antonin
# ## Created date:11/11/24;;
# ## Updated date:11/11/24;;


# ##################
# #---PARAMETERS---#
# ##################

# #{
#   parameter: min_date_parameter {
#     type: date
#     group_label: "Date Filter Parameters"
#     description: "Use this field to select the minimum date to include."
#   }

#   parameter: max_date_parameter {
#     type: date
#     group_label: "Date Filter Parameters"
#     description: "Use this field to select the maximum date to include."
#   }

# #}

# ############
# #---SETS---#
# ############

# #{
#   set: detail {
#     fields: [
#         platform_invoice_id,
#         netsuite_invoice_id,
#         platform_invoice_status,
#         platform_invoice_type,
#         platform_contract_id,
#         platform_contract_type_main,
#         platform_invoice_issued_date,
#         platform_invoice_paid_date,
#         platform_credit_note_issued_date,
#         total_platform_amount_usd,
#         total_platform_amount_lc,
#         total_netsuite_amount_usd,
#         total_netsuite_amount_lc,
#         total_diff_platform_minus_netsuite_usd,
#         total_diff_platform_minus_netsuite_lc
#     ]
#   }
# #}

# #########################
# #---CUSTOM DIMENSIONS---#
# #########################

# #{

#   dimension: is_invoice_issued_within_date {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_invoice_issued_date} is not null and
#           coalesce({% parameter min_date_parameter %} <= ${platform_invoice_issued_date}, true) and
#           coalesce({% parameter max_date_parameter %} > ${platform_invoice_issued_date}, true), true, false) ;;
#     description: "Is the invoice issued date within the Min/Max Date Parameters"
#   }

#   dimension: is_invoice_paid_after_date {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff((${platform_invoice_paid_date} is not null and
#           coalesce({% parameter max_date_parameter %} <= ${platform_invoice_paid_date}, true))
#           or (${platform_invoice_paid_date} is null), true, false);;
#     description: "Is the invoice paid date after the Max Date Parameters."
#   }

#   dimension: is_ic_payment {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_invoice_type} = 'PAYMENT' and ${platform_contract_type_main} = 'ic', true, false);;
#     description: "Is the invoice an IC Payment"
#   }

#   dimension: is_saas_fee {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_contract_id} = '-208', true, false);;
#     description: "Is the invoice a saas fee"
#   }

#   dimension: is_shield_deposit_to_customer {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_invoice_type} = 'SHIELD_DEPOSIT' and ${platform_payment_method} = 'internal', true, false);;
#     description: "Is the invoice a shield deposit issued to a customer"
#   }

#   dimension: is_shield_deposit_pending {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_invoice_type} = 'SHIELD_DEPOSIT' and ${platform_invoice_status} = 'pending', true, false);;
#     description: "Is the invoice a shield deposit with status pending"
#   }

#   dimension: is_invoice_status_valid {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff((${platform_invoice_status} in ('paid', 'processing', 'pending'))
#         or (${platform_invoice_status} in ('credited', 'refunded') and (${platform_credit_note_issued_date} is null
#             or ${platform_credit_note_issued_date} >= {% parameter max_date_parameter %})), true, false);;
#     description: "Is the invoice status valid after Max Data Parameter"
#   }

#   dimension: is_invoice_type_valid {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_invoice_type} not in ('GP_FUNDING_STATEMENT', 'GP_DEPOSIT_STATEMENT', 'CREDIT_NOTE', 'PREPAID_BILLING_FUNDING_STATEMENT', 'EOR_FUNDING_STATEMENT', 'US_PAYROLL_FUNDING_STATEMENT'), true, false);;
#     description: "Is the invoice type valid not ('GP_FUNDING_STATEMENT', 'GP_DEPOSIT_STATEMENT', 'CREDIT_NOTE', 'PREPAID_BILLING_FUNDING_STATEMENT', 'EOR_FUNDING_STATEMENT', 'US_PAYROLL_FUNDING_STATEMENT')"
#   }

#   dimension: is_invoice_platform_paid_tms_unpaid_at_date {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${platform_parent_invoice_fintech_invoice_payment_status} = 'unpaid'
#             and ${platform_parent_invoice_status} = 'paid'
#             and ${platform_parent_invoice_deel_organization_type} = 'deel_external'
#             and ${platform_organization_id} != '28167'
#             and coalesce(${platform_parent_invoice_paid_date} < {% parameter max_date_parameter %}, true)
#             and ${platform_parent_invoice_paid_date} >= '2021-01-01', true, false) ;;
#     description: "Is the invoice marked as paid in platform but not in tms."
#   }

#   dimension: is_invoice_open_at_date {
#   type: yesno
#   group_label: "Open invoice definition booleans"
#   sql: iff(${is_invoice_issued_within_date} = true
#         and ${is_invoice_paid_after_date} = true
#         and ${is_invoice_status_valid} = true
#         and ${is_invoice_type_valid} = true
#         and ${is_ic_payment} = false
#         and ${is_saas_fee} = false
#         and ${is_shield_deposit_to_customer} = false
#         and ${is_shield_deposit_pending} = false, true, false);;
#     description: "Defines if all booleans are matching open invoice definition."
#   }

#   dimension: is_invoice_matching_all_requirements {
#     type: yesno
#     group_label: "Open invoice definition booleans"
#     sql: iff(${is_invoice_open_at_date} = true
#             or ${is_invoice_platform_paid_tms_unpaid_at_date} = true, true, false);;
#     description: "Defines if all booleans are matching open invoice definition & tms unpaid defintion."
#   }

#   dimension: reconciliation_reason {
#     type: string
#     sql: case
#           when ${is_invoice_open_at_date} then 'invoice_open_at_date'
#           when ${is_invoice_platform_paid_tms_unpaid_at_date} then 'platform_paid_tms_unpaid_at_date'
#           else 'not matching requirements'
#         end;;
#     description: "Field indicating for which reason this field is considered in the reconciliation."
#   }

# #}

# #################
# #--- MEASURES ---#
# #################

# #{

#     measure: total_platform_amount_lc {
#     type: sum
#     sql: ${platform_amount} ;;
#     value_format_name: decimal_0
#     description: "Platform - Total local currency amount of the open invoice."
#     drill_fields: [detail*]
#   }

#   measure: total_platform_amount_usd {
#     type: sum
#     sql: ${platform_amount_usd} ;;
#     value_format_name: currency_value_format
#     description: "Platform - Total USD amount of the open invoice."
#     drill_fields: [detail*]
#   }

#   measure: total_netsuite_amount_lc {
#     type: sum
#     sql: ${netsuite_amount} ;;
#     value_format_name: decimal_0
#     description: "Netsuite - Total local currency amount of the open invoice."
#     drill_fields: [detail*]
#   }

#   measure: total_netsuite_amount_usd {
#     type: sum
#     sql: ${netsuite_amount_usd} ;;
#     value_format_name: currency_value_format
#     description: "Netsuite - Total USD amount of the open invoice."
#     drill_fields: [detail*]
#   }

#   measure: total_diff_platform_minus_netsuite_lc {
#     type: sum
#     sql: ${diff_platform_minus_netsuite} ;;
#     value_format_name: decimal_0
#     description: "Total Diff local amount between platform and netsuite"
#     drill_fields: [detail*]
#   }

#   measure: total_diff_platform_minus_netsuite_usd {
#     type: sum
#     sql: ${diff_platform_minus_netsuite_usd} ;;
#     value_format_name: currency_value_format
#     description: "Total Diff USD amount between platform and netsuite."
#     drill_fields: [detail*]
#   }

# #}

# #########################################
# #---DUMMY MEASURES - FOR DRILL DOWN SETS---#
# #########################################

# #{
# #}

# }
