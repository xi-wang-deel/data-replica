include: "../base/reconciliation_contractor_union.view.lkml"

view: +reconciliation_contractor_union {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:06/17/25;;
## Updated date:06/17/25;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{

    parameter: min_date_parameter {
        type: date
        group_label: "Date Filter Parameters"
        description: "Use this field to select the minimum date to include."
    }

    parameter: max_date_parameter {
        type: date
        group_label: "Date Filter Parameters"
        description: "Use this field to select the minimum date to include."
    }

#}

############
#---SETS---#
############

#{

    set: detail {
        fields: [
            ns_transaction_id,
            ns_journal_entry_id,
            ns_account_number,
            ns_profile_id,
            ns_external_id,
            contract_id,
            organization_id,
            direction,
            source,
            match_case_description,
            amount_usd,
            ns_amount_usd,
            diff_usd,
            platform_date,
            ns_transaction_date,
            ns_posting_date,
            ns_created_by_email
        ]
    }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

    dimension: is_date_within_parameters {
    type: yesno
    sql: (${platform_date} is not null
            and coalesce({% parameter min_date_parameter %} <= ${platform_date}, true)
            and coalesce({% parameter max_date_parameter %} > ${platform_date}, true)) ;;
    description: "Is the invoice payment/payment date Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    sql: ((${ns_transaction_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_transaction_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${ns_transaction_date}, true))
          and (${ns_reversal_date} is null or ${ns_reversal_date} >= {% parameter max_date_parameter %})) ;;
    description: "Is the NS Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      iff(coalesce(${is_date_within_parameters}, false) or coalesce(${is_ns_date_within_parameters}, false), true, false) ;;
    description: "If either deposit date or NS Date are within the Min/Max Date Parameters."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count_distinct
    sql: ${unique_key} ;;
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events"
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount"
    drill_fields: [detail*]
  }

  measure: total_ns_amount_usd {
    type: sum
    sql: ${ns_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount from NS"
    drill_fields: [detail*]
  }

  measure: total_diff_usd {
    type: sum
    group_label: " Diff"
    sql: ${diff_usd} ;;
    value_format_name: usd_0
    description: "Total difference between deposit usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }

  measure: total_abs_diff_usd {
    type: sum
    group_label: " Diff"
    sql: abs(${diff_usd}) ;;
    value_format_name: usd_0
    description: "Total difference between deposit usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
