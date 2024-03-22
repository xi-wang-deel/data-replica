view: revenues {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.fact_revenues
    -- if prod -- analytics.dbt_revenue.fact_revenues
    ;;

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: ${TABLE}."REVENUE_KEY" ;;
  }

  dimension: account_owner_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }

  dimension: previous_account_owner_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."PREVIOUS_ACCOUNT_OWNER_ID" ;;
  }

  dimension: ref_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}."INVOICE_OID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: modification_category {
    type: string
    sql: ${TABLE}."MODIFICATION_CATEGORY" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}."REVENUE_STREAM_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: is_new_company {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY" = 1 ;;
  }

  dimension: is_new_company_1mth {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_1MTH" = 1 ;;
  }

  dimension: is_new_company_2mths {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_2MTHS" = 1 ;;
  }

  dimension: is_new_company_2mths_partnerships {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_2MTHS_PARTNERSHIPS" = 1 ;;
  }

  dimension: is_new_company_4mths {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_4MTHS" = 1 ;;
  }

  dimension: is_new_company_6mths {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_6MTHS" = 1 ;;
  }

  dimension: is_new_company_12mths {
    type: yesno
    group_label: "Is new company?"
    sql: ${TABLE}."IS_NEW_COMPANY_12MTHS" = 1 ;;
  }

  dimension: is_new_contract {
    type: yesno
    sql: ${TABLE}."IS_NEW_CONTRACT" = 1 ;;
  }

  dimension: is_org_active_in_revenue_month {
    type: yesno
    sql: ${TABLE}."IS_ORG_ACTIVE_IN_REVENUE_MONTH" = 1 ;;
  }

  dimension: is_fake_account {
    type: yesno
    sql: ${TABLE}."IS_FAKE_ACCOUNT" = 1 ;;
  }

  dimension: revenue_activity_type {
    type: string
    sql: ${TABLE}."REVENUE_ACTIVITY_TYPE" ;;
  }

  dimension: company_description {
    type: string
    sql: ${TABLE}."COMPANY_DESCRIPTION" ;;
  }

  dimension_group: revenue {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."REVENUE_DATE" ;;
  }

  dimension_group: sales_revenue {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_REVENUE_DATE" ;;
  }

  dimension: is_delayed_revenue {
    type: yesno
    sql:
      case
        when date_trunc('month', ${TABLE}."REVENUE_DATE") != date_trunc('month', ${TABLE}."SALES_REVENUE_DATE") then TRUE
        else FALSE
      end ;;
  }

  dimension_group: rev_day_of_month {
    type: time
    view_label: "_PoP"
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
    ]
    sql: ${TABLE}."REVENUE_DATE" ;;
  }

  dimension: revenue_usd {
    type: number
    hidden: yes
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }

  dimension: revenue_local_currency {
    type: number
    hidden: yes
    sql: ${TABLE}."REVENUE_IN_LOCAL_CURRENCY" ;;
  }

  dimension: local_currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: invoice_amount_usd {
    type: number
    value_format: "$0.00"
    sql: ${TABLE}."INVOICE_AMOUNT_USD" ;;
  }

  dimension: is_pro_rata {
    type: yesno
    sql: ${TABLE}."IS_PRO_RATA" = true ;;
  }

  dimension: pro_rata_percentage {
    type: number
    label: "Pro-Rata %"
    value_format: "0.00%"
    sql: ${TABLE}."PRO_RATA_PERCENTAGE" ;;
  }

  dimension: account_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  # proof of concept for core dimensions
  dimension: business_unit {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  dimension: new_revenue_type {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."NEW_REVENUE_TYPE" ;;
  }

  dimension: account_csm_segment {
    label: "Account CSM Segment"
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_CSM_SEGMENT" ;;
    description: "Account CSM Segment based on the Organization."
  }

  dimension: deel_region {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."DEEL_REGION" ;;
    description: "Deel Region based on the Organization's Legal Entity country code."
  }


  ####### CUSTOM DIMENSIONS #######

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_revenue {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${dynamic_recognition_date}
        when {% parameter timeframe_picker %} = 'Week' then ${dynamic_recognition_week}
        when {% parameter timeframe_picker %} = 'Month' then ${dynamic_recognition_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${dynamic_recognition_quarter}
      end ;;
  }

  parameter: core_dimensions_parameter {
    group_label: "Core Dimensions"
    type: unquoted
    description: "Parameter field to select a core dimension."
    allowed_value: {
      label: "Business Unit"
      value: "business_unit"
    }

    allowed_value: {
      label: "Revenue Type"
      value: "revenue_type"
    }

    allowed_value: {
      label: "Account CSM Segment"
      value: "account_csm_segment"
    }

    allowed_value: {
      label: "Deel Region"
      value: "deel_region"
    }
  }

  ####### MEASURES  #######

  measure: revenue_in_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${revenue_usd} ;;
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
      organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: revenue_in_local_currency {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${revenue_local_currency} ;;
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
      organization.company_name, organization.company_size, revenue_in_local_currency]
  }

  measure: revenue_mtd_in_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${dynamic_recognition_raw})
      THEN ${revenue_usd} ELSE NULL END ;;
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
      organization.company_name, organization.company_size, revenue_mtd_in_usd]
  }

  measure: count {
    type: count
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
      organization.company_name, organization.company_size, revenue_mtd_in_usd]
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: arr_in_usd {
    type: sum
    precision: 2
    label: "ARR in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."ARR_IN_USD" ;;
  }

  measure: mrr_in_usd {
    type: sum
    precision: 2
    label: "MRR in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_IN_USD" ;;
  }

  measure: mrr_mtd_in_usd {
    type: sum
    precision: 2
    label: "MRR Mtd in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${dynamic_recognition_raw})
      THEN ${TABLE}."MRR_IN_USD" ELSE NULL END;;
  }

  measure: eor_revenue_in_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${revenue_stream.revenue_category} in ('EOR')
      THEN ${revenue_usd} ELSE 0 END;;
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_mtd_in_usd]
  }

  measure: avg_revenue_in_usd {
    type: average
    precision: 2
    label: "AVG revenue in USD"
    # value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${revenue_usd} > 0 then ${revenue_usd} end ;;
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream,
      organization.company_name, organization.company_size, revenue_in_usd]
  }

  parameter: recognition_type_parameter {
    type: unquoted
    allowed_value: {label: "Finance recognition" value: "finance_recognition"}
    allowed_value: {label: "Sales recognition" value: "sales_recognition"}
  }

  dimension_group: dynamic_recognition {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql:
          {% if recognition_type_parameter._parameter_value == 'sales_recognition' %}
            ${TABLE}."SALES_REVENUE_DATE"
          {% elsif recognition_type_parameter._parameter_value == 'finance_recognition' %}
            ${TABLE}."REVENUE_DATE"
          {% else %}
            ${TABLE}."REVENUE_DATE"
          {% endif %} ;;
  }

  dimension: dynamic_core_dimension {
    group_label: "Core Dimensions"
    type: string
    description: "Uses the relevant dimension based on the field selected in core_dimensions_parameter."
    sql:
    {% if core_dimensions_parameter._parameter_value == 'business_unit' %}
      ${business_unit}
    {% elsif core_dimensions_parameter._parameter_value == 'revenue_type' %}
      ${new_revenue_type}
    {% elsif core_dimensions_parameter._parameter_value == 'account_csm_segment' %}
      ${account_csm_segment}
    {% elsif core_dimensions_parameter._parameter_value == 'deel_region' %}
      ${deel_region}
    {% else %}
      NULL
    {% endif %}
    ;;
  }

  dimension: filter_main_dimensions_only {
    group_label: "Core Dimensions"
    type:  yesno
    description: "Used as a filter to only show specific values after the core_dimensions_parameter has been selected."
    sql:
    {% if core_dimensions_parameter._parameter_value == 'business_unit' %}
      ${business_unit} in ('Contractor', 'EOR', 'Financial Services', 'Payroll', 'Mobility')
    {% elsif core_dimensions_parameter._parameter_value == 'revenue_type' %}
      ${new_revenue_type} in ('SaaS Subscription', 'FX', 'Payment Processing', 'Services', 'Client funds Interests')
    {% elsif core_dimensions_parameter._parameter_value == 'account_csm_segment' %}
      ${account_csm_segment} in ('SMB L2', 'SMB - Scale', 'MM L1', 'MM L2', 'SMB L1')
    {% elsif core_dimensions_parameter._parameter_value == 'deel_region' %}
      true
    {% endif %}
    ;;
  }

}
