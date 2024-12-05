include: "/looker/views/dbt_treasury/base/treasury_cash_classified.view.lkml"

view: +treasury_cash_classified {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-05-24
## Updated date: 2024-05-24


##################
#---PARAMETERS---#
##################

#{
  parameter: cash_parameter_1_filter {
    description: ""
    type: string
    default_value: "Category 1"
    allowed_value: { value: "Category 1" }
    allowed_value: { value: "Category 2" }
    allowed_value: { value: "Category 3" }
    allowed_value: { value: "Provider" }
    allowed_value: { value: "Category Method" }
    allowed_value: { value: "Contract Type" }
    allowed_value: { value: "Direction" }
    allowed_value: { value: "Currency" }
  }

  dimension: cash_parameter_1 {
    type: string
    description: "Invoice amount selection"
    sql:
        CASE
          WHEN {% parameter cash_parameter_1_filter %} = 'Category 1' THEN ${cash_category_l1}
          WHEN {% parameter cash_parameter_1_filter %} = 'Category 2' THEN ${cash_category_l2}
          WHEN {% parameter cash_parameter_1_filter %} = 'Category 3' THEN ${cash_category_l3}
          WHEN {% parameter cash_parameter_1_filter %} = 'Provider' THEN ${provider}
          WHEN {% parameter cash_parameter_1_filter %} = 'Category Method' THEN ${cash_category_method}
          WHEN {% parameter cash_parameter_1_filter %} = 'Contract Type' THEN ${contract_type}
          WHEN {% parameter cash_parameter_1_filter %} = 'Direction' THEN ${direction}
          WHEN {% parameter cash_parameter_1_filter %} = 'Currency' THEN ${currency}

          END ;;
  }


  parameter: cash_parameter_2_filter {
    description: ""
    type: string
    default_value: "Category 2"
    allowed_value: { value: "Category 1" }
    allowed_value: { value: "Category 2" }
    allowed_value: { value: "Category 3" }
    allowed_value: { value: "Provider" }
    allowed_value: { value: "Category Method" }
    allowed_value: { value: "Contract Type" }
    allowed_value: { value: "Direction" }
    allowed_value: { value: "Currency" }
  }

  dimension: cash_parameter_2 {
    type: string
    description: "Invoice amount selection"
    sql:
            CASE
              WHEN {% parameter cash_parameter_2_filter %} = 'Category 1' THEN ${cash_category_l1}
              WHEN {% parameter cash_parameter_2_filter %} = 'Category 2' THEN ${cash_category_l2}
              WHEN {% parameter cash_parameter_2_filter %} = 'Category 3' THEN ${cash_category_l3}
              WHEN {% parameter cash_parameter_2_filter %} = 'Provider' THEN ${provider}
              WHEN {% parameter cash_parameter_2_filter %} = 'Category Method' THEN ${cash_category_method}
              WHEN {% parameter cash_parameter_2_filter %} = 'Contract Type' THEN ${contract_type}
              WHEN {% parameter cash_parameter_2_filter %} = 'Direction' THEN ${direction}
              WHEN {% parameter cash_parameter_2_filter %} = 'Currency' THEN ${currency}
              END ;;
  }


  parameter: cash_parameter_3_filter {
    description: ""
    type: string
    default_value: "Category 3"
    allowed_value: { value: "Category 1" }
    allowed_value: { value: "Category 2" }
    allowed_value: { value: "Category 3" }
    allowed_value: { value: "Provider" }
    allowed_value: { value: "Category Method" }
    allowed_value: { value: "Contract Type" }
    allowed_value: { value: "Direction" }
    allowed_value: { value: "Currency" }
  }

  dimension: cash_parameter_3 {
    type: string
    description: "Invoice amount selection"
    sql:
            CASE
              WHEN {% parameter cash_parameter_3_filter %} = 'Category 1' THEN ${cash_category_l1}
              WHEN {% parameter cash_parameter_3_filter %} = 'Category 2' THEN ${cash_category_l2}
              WHEN {% parameter cash_parameter_3_filter %} = 'Category 3' THEN ${cash_category_l3}
              WHEN {% parameter cash_parameter_3_filter %} = 'Provider' THEN ${provider}
              WHEN {% parameter cash_parameter_3_filter %} = 'Category Method' THEN ${cash_category_method}
              WHEN {% parameter cash_parameter_3_filter %} = 'Contract Type' THEN ${contract_type}
              WHEN {% parameter cash_parameter_3_filter %} = 'Direction' THEN ${direction}
              WHEN {% parameter cash_parameter_3_filter %} = 'Currency' THEN ${currency}
              END ;;
  }

  dimension: exclude_intercompay {
    type: yesno
    group_label: " Booleans"
    sql: ${cash_category_l1} != 'intercompany' ;;
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        unique_key,
        financial_transaction_id,
        reconciliation_id,
        financial_account_id,
        direction,
        invoice_payment_method,
        deel_platform_type,
        currency,
        provider,
        invoice_type,
        full_cash_category,
        cash_category_l1,
        cash_category_l2,
        cash_category_l3,
        cash_category_method,
        contract_type,
        amount_usd,
        created_at_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: net_amount_usd {
    type: number
    value_format_name: usd
    description: "Financial transaction amount, with negative OUTGOING transactions"
    sql: iff(${direction} = 'OUTGOING', ${amount_usd} * -1, ${amount_usd}) ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_amount_usd {
    type: sum
    value_format_name: million_value_format
    sql: ${net_amount_usd} ;;
    drill_fields: [detail*]
  }
  measure: sum_incoming_amount_usd {
    type: sum
    filters: [direction: "INCOMING"]
    value_format_name: million_value_format
    sql: ${net_amount_usd} ;;
    drill_fields: [detail*]
  }
  measure: sum_outgoing_amount_usd {
    type: sum
    filters: [direction: "OUTGOING"]
    value_format_name: million_value_format
    sql: ${net_amount_usd} ;;
    drill_fields: [detail*]
  }
  measure: sum_abs_amount_usd {
    type: sum
    value_format_name: million_value_format
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
