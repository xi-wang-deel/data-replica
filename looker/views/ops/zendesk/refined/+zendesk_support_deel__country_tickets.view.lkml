#include: "../base/zendesk_support_deel__country_tickets.view.lkml"
#view: +zendesk_support_deel__country_tickets {
#
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'ELIJAH_EVANS' ;;
### Created date:12/14/23;;
### Updated date:12/14/24;;
### Description:' 'Country Tickets Base Model;;
#
##}
#
###################
##------SETS------#
###################
#
##{
#  set: drill_for_bens {
#    ##fields: [month_date, zendesk_employee_country, tickets, support_tickets_per_contract, avg_monthly_eor_contracts_w_benefits]
#    fields: [month_date, zendesk_employee_country, support_tickets_per_contract, avg_monthly_eor_contracts_w_benefits]
#  }
#
#  #}
#
###################
##---DIMENSIONS---#
###################
#
##{
#
##}
#
###################
##---MEASURES---  #
###################
#
##{
#
#
#  measure: monthly_eor_contracts_w_benefits {
#    type: sum
#    description: "Average number of EOR contracts per month with benefits."
#    sql: ${avg_monthly_eor_contracts_w_benefits} ;;
#    drill_fields: [drill_for_bens*]
#  }
#
#  measure: avg_tickets_per_contract {
#    type: average
#    description: "Average number of support tickets per contract"
#    sql: ${support_tickets_per_contract} ;;
#    value_format_name: "percent_2"
#    drill_fields: [drill_for_bens*]
#  }
#
#  measure: count_tickets {
#    type: sum
#    sql: ${total_tickets} ;;
#    description: "Count of total Zendesk tickets"
#    drill_fields: [drill_for_bens*]
#  }
#
#  measure: count_l1_pension_tickets {
#    type: sum
#    sql: ${l1_pension_tickets} ;;
#    description: "Count of L1 Pension Zendesk tickets"
#    drill_fields: [drill_for_bens*]
#  }
#
#  measure: count_l2_pension_tickets {
#    type: sum
#    sql: ${l2_pension_tickets} ;;
#    description: "Count of L2 Pension Zendesk tickets"
#    drill_fields: [drill_for_bens*]
#  }
#
#  measure: count_l1_health_tickets {
#    type: sum
#    sql: ${l1_health_tickets} ;;
#    description: "Count of L1 Health Benefits Zendesk tickets"
#    drill_fields: [drill_for_bens*, tickets.tickets_view_pure_set*]
#  }
#
#  measure: count_l2_health_tickets {
#    type: sum
#    sql: ${l2_health_tickets} ;;
#    description: "Count of L2 Health Benefits Zendesk tickets"
#    drill_fields: [tickets.tickets_view_pure_set*]
#  }
#
##}
#   }
#
