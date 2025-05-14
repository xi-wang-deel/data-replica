include: "../base/fact_whitelabel_reseller_metrics.view.lkml"
  view: +fact_whitelabel_reseller_metrics {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-07-22
## Updated date: yyyy-mm-dd


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{
    measure: count_resellers {
      type: count_distinct
      filters: [client_category: "reseller only, white-label reseller"]
      sql: ${organization_id} ;;
      description: "Count distinct number of reseller organizations"
    }

    measure: count_resellers_only_orgs {
      type: count_distinct
      filters: [client_category: "reseller only"]
      sql: ${organization_id} ;;
      description: "Count distinct number of reseller only organizations"
    }

    measure: count_white_label_orgs {
      type: count_distinct
      filters: [is_whitelabel_enabled: "yes"]
      sql: ${organization_id} ;;
      description: "Count distinct number of organizations enabled white label"
    }

    measure: count_white_label_only_orgs {
      type: count_distinct
      filters: [client_category: "white-label only"]
      sql: ${organization_id} ;;
      description: "Count distinct number of organizations that are white label only"
    }

    measure: count_won_orgs {
      type: count_distinct
      filters: [has_first_won_opportunity: "yes"]
      sql: ${organization_id} ;;
      description: "Indicates if the organization has at least one Closed Won opportunity. Source from Salesforce Opportunities. Note that not all orgs have matching records in salesforce."
    }

    measure: total_revenue_usd {
      type: sum
      sql: ${revenue_usd} ;;
      value_format_name: currency_value_format
      group_label: "Revenue Metrics"
      description: "Sum of revenue in usd"
    }

    measure: total_arr_usd {
      type: sum
      sql: ${arr_usd} ;;
      value_format_name: currency_value_format
      group_label: "Revenue Metrics"
      description: "Sum of arr in usd"
    }

    measure: total_arr_usd_since_first_won {
      type: sum
      sql: ${arr_usd_since_first_won} ;;
      value_format_name: currency_value_format
      filters: [has_first_won_opportunity: "yes"]
      group_label: "Revenue Metrics"
      description: "ARR in USD from the month of first Closed Won opportunity onward. Source from Salesforce Opportunties."
    }

    measure: total_active_contracts {
      type: sum
      sql: ${count_active_contracts} ;;
      group_label: "Contract Metrics"
      description: "Total number of active contracts"
    }

    measure: total_active_gp_contracts {
      type: sum
      sql: get(${contract_count_details},'gp') ;;
      group_label: "Contract Metrics"
      description: "Total number of active GP contracts"
    }

    measure: total_active_eor_contracts {
      type: sum
      sql: get(${contract_count_details},'eor') ;;
      group_label: "Contract Metrics"
      description: "Total number of active EOR contracts"
    }

    measure: total_active_ic_contracts {
      type: sum
      sql: get(${contract_count_details},'ic') ;;
      group_label: "Contract Metrics"
      description: "Total number of active IC contracts"
    }

    measure: total_active_hris_contracts {
      type: sum
      sql: get(${contract_count_details},'hris') ;;
      group_label: "Contract Metrics"
      description: "Total number of active HRIS contracts"
    }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }
