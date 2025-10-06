view: revenues {
  sql_table_name:
    -- if dev -- dev_analytics.revenue.fact_revenues
    -- if prod -- analytics.revenue.fact_revenues
    ;;

  dimension: primary_key {
    type: string
    primary_key: yes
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

  dimension: line_item_id {
    type: number
    sql: ${TABLE}."LINE_ITEM_ID" ;;
  }

  dimension: line_item_type {
    type: string
    sql: ${TABLE}."LINE_ITEM_TYPE" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_revenue_status_code {
    type: string
    hidden: yes
    sql: ${TABLE}."ORGANIZATION_REVENUE_STATUS" ;;
  }

  dimension: organization_revenue_status {
    type: string
    group_label: "Organization Revenue Status"
    description: "The organization's revenue status for the month. Revenues without an organization ID are tagged as \"No Organization\"."
    sql: decode(${organization_revenue_status_code},
                'pre-saas', 'Pre-SaaS',
                'new_business', 'New Business',
                'post_churn', 'Post Churn',
                'existing_business', 'Existing Business',
                'No Organization') ;;
  }

  dimension: is_new_business {
    type: yesno
    group_label: "Organization Revenue Status"
    description: "Revenue is in the month where the organization is considered a New Business (first month of SaaS Revenue)."
    sql: ${organization_revenue_status_code} = 'new_business' ;;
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
    sql: ${TABLE}."IS_FAKE_ACCOUNT" = 1;;
  }

  dimension_group: revenue {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."REVENUE_DATE" ;;
  }

  dimension_group: revenue_ts {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    description: "Timestamp from revenue date. This is the date that revenue is recognized"
    sql: ${TABLE}."REVENUE_DATE_TS" ;;
  }

  dimension_group: sales_revenue {
    type: time
    timeframes: [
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

  dimension: saas_revenue_usd {
    type: number
    hidden: yes
    sql:
      case when ${TABLE}."NEW_REVENUE_TYPE" = 'SaaS Subscription' then ${TABLE}."REVENUE_IN_USD" end
    ;;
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
  dimension: region {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of the Organization's Account Owner."
  }

  dimension: sub_region {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub Region of the Organization's Account Owner."
  }

  dimension: segment {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment of the Organization's Account Owner."
  }

  dimension: business_unit {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
    case_sensitive: no
  }

  dimension: primary_product_code {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Field to categorize data by different primary products owned by BU's within Deel. This field is utilizing the revenue_stream_id and business_unit to map to primary product codes."
  }

  dimension: new_revenue_type {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."NEW_REVENUE_TYPE" ;;
  }

  dimension: revenue_category {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."REVENUE_CATEGORY" ;;
  }

  dimension: new_revenue_stream {
    group_label: "Core Dimensions"
    type: string
    sql: ${TABLE}."NEW_REVENUE_STREAM" ;;
  }

  dimension: governing_company {
    type: string
    sql: ${TABLE}."GOVERNING_COMPANY" ;;
    description: "The internal company (Deel, PayGroup, or PaySpace) that manages this revenue stream."
  }

  dimension: org_product_lifecycle_status {
    type: string
    sql: ${TABLE}.org_product_lifecycle_status ;;
    description: "Classifying revenues by new_logo, cross_sell, or existing_business, depending on whether the primary product had SaaS Revenue in the last 6 months."
  }

  dimension: arr_in_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}."ARR_IN_USD" ;;
  }

  dimension: mrr_in_usd_dim {
    hidden: yes
    type: number
    sql: ${TABLE}."MRR_IN_USD" ;;
  }


  ####### CUSTOM DIMENSIONS #######

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: unquoted
    allowed_value: { value: "Daily" }
    allowed_value: { value: "Weekly" }
    allowed_value: { value: "Monthly" }
    allowed_value: { value: "Quarterly" }
    allowed_value: { value: "Yearly" }
  }

  dimension: dynamic_timeframe_revenue {
    label: "{%
    if timeframe_picker._is_filtered and timeframe_picker._parameter_value == 'Daily' %}Revenue Date{%
    elsif timeframe_picker._is_filtered and timeframe_picker._parameter_value == 'Weekly' %}Revenue Week{%
    elsif timeframe_picker._is_filtered and timeframe_picker._parameter_value == 'Quarterly' %}Revenue Quarter{%
    elsif timeframe_picker._is_filtered and timeframe_picker._parameter_value == 'Yearly' %}Revenue Year{%
    elsif timeframe_picker._is_filtered and timeframe_picker._parameter_value == 'Monthly' %}Revenue Month{%
    else %}Dynamic Date Granularity{%
    endif %}"
    sql:
      {% if timeframe_picker._parameter_value == 'Daily' %}
        ${dynamic_recognition_date}
      {% elsif timeframe_picker._parameter_value == 'Weekly' %}
        ${dynamic_recognition_week}
      {% elsif timeframe_picker._parameter_value == 'Monthly' %}
        ${dynamic_recognition_month}
      {% elsif timeframe_picker._parameter_value == 'Quarterly' %}
        ${dynamic_recognition_quarter}
      {% elsif timeframe_picker._parameter_value == 'Yearly' %}
        ${dynamic_recognition_year}
      {% else %}
        ${dynamic_recognition_month}
      {% endif %} ;;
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
      label: "Primary Product"
      value: "primary_product_code"
    }

    allowed_value: {
      label: "Revenue Type"
      value: "new_revenue_type"
    }

    allowed_value: {
      label: "Revenue Stream"
      value: "new_revenue_stream"
    }

    allowed_value: {
      label: "Region"
      value: "region"
    }

    allowed_value: {
      label: "Sub Region"
      value: "sub_region"
    }

    allowed_value: {
      label: "Segment"
      value: "segment"
    }
  }

  # Dimensions for ARR calculation
  dimension: is_current_quarter {
    hidden: yes
    type: yesno
    sql: date_trunc(quarter, ${TABLE}.revenue_date) = date_trunc(quarter, current_date()) ;;
  }

  dimension: is_latest_complete_month_in_quarter {
    hidden: yes
    type: yesno
    sql: case
          when date_trunc(quarter, ${TABLE}.revenue_date) < date_trunc(quarter, current_date()) then month(${TABLE}.revenue_date) in (3,6,9,12)
          -- month 1 in current quarter, then aggregate month 1
          when ${is_current_quarter} and month(current_date()) in (1,4,7,10) then month(${TABLE}.revenue_date) in (1,4,7,10)
          -- month 2 or 3 in current quarter, then aggregate previous month
          when ${is_current_quarter} then month(${TABLE}.revenue_date) = month(current_date()) - 1
          else false
      end ;;
    description: "Boolean field to select the revenue_dates used for aggregating quarterly metrics by choosing the latest complete revenue_date in the quarter.
    For past quarters, it is always Mar/Jun/Sep/Dec.
    If we are in month 1 in the current quarter, aggregate month 1.
    If we are in month 2 or 3 in the current quarter, aggregate the previous month (i.e. the latest complete month).
    All other months are false/not used."
  }

  dimension: is_current_year {
    hidden: yes
    type: yesno
    sql: year(${TABLE}.revenue_date) = year(current_date()) ;;
  }

  dimension: is_latest_complete_month_in_year {
    hidden: yes
    type: yesno
    sql: case
        when year(${TABLE}.revenue_date) < year(current_date()) then month(${TABLE}.revenue_date) = 12
        -- month 1 in current year, then aggregate month 1
        when ${is_current_year} and month(current_date()) = 1 then month(${TABLE}.revenue_date) = 1
        -- all other months in current year, then aggregate previous month
        when ${is_current_year} then month(${TABLE}.revenue_date) = month(current_date()) - 1
        else false
    end ;;
    description: "Boolean field to select the revenue_dates used for aggregating yearly metrics by choosing the latest complete revenue_date in the year.
    For past years, it is always Dec.
    If we are in month 1 in the current year, aggregate month 1.
    For all other months in the current year, aggregate the latest complete month.
    All other months are false/not used."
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

  measure: arr_in_usd {
    type: sum
    precision: 2
    label: "ARR in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:
      {% if revenue_year._is_selected %}
        case when ${is_latest_complete_month_in_year} then ${arr_in_usd_dim} end
      {% elsif timeframe_picker._parameter_value == 'Yearly' and dynamic_timeframe_revenue._is_selected %}
        case when ${is_latest_complete_month_in_year} then ${arr_in_usd_dim} end
      {% elsif revenue_quarter._is_selected %}
        case when ${is_latest_complete_month_in_quarter} then ${arr_in_usd_dim} end
      {% elsif timeframe_picker._parameter_value == 'Quarterly' and dynamic_timeframe_revenue._is_selected %}
        case when ${is_latest_complete_month_in_quarter} then ${arr_in_usd_dim} end
      {% elsif revenue_month._is_selected %}
        ${arr_in_usd_dim}
      {% elsif revenue_date._is_selected or revenue_week._is_selected or dynamic_timeframe_revenue._is_selected %}
        -- remaining timeframe_picker values are Monthly, Weekly, or Daily, all of which can be aggregated
        ${arr_in_usd_dim}
      {% else %}
        -- when no timeframe is selected, default to summing everything
        ${arr_in_usd_dim}
      {% endif %} ;;
    description: "Sum of ARR in USD, which is revenue where is_recurring = true and multiplied by 12. If reporting_quarter/year is selected or the dynamic timeframe is selected to Quarterly/Yearly, then the ARR is from latest complete month in the granularity selected. If reporting_date/week/month is selected or the dynamic timeframe is selected to Daily/Weekly/Quarterly, then sum the ARR in the period. If no reporting/dynamic timeframe is selected, then defaults to summing the whole timeframe."
  }

  measure: mrr_in_usd {
    type: sum
    precision: 2
    label: "MRR in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:
      {% if revenue_year._is_selected %}
      case when ${is_latest_complete_month_in_year} then ${mrr_in_usd_dim} end
      {% elsif timeframe_picker._parameter_value == 'Yearly' and dynamic_timeframe_revenue._is_selected %}
      case when ${is_latest_complete_month_in_year} then ${mrr_in_usd_dim} end
      {% elsif revenue_quarter._is_selected %}
      case when ${is_latest_complete_month_in_quarter} then ${mrr_in_usd_dim} end
      {% elsif timeframe_picker._parameter_value == 'Quarterly' and dynamic_timeframe_revenue._is_selected %}
      case when ${is_latest_complete_month_in_quarter} then ${mrr_in_usd_dim} end
      {% elsif revenue_month._is_selected %}
      ${mrr_in_usd_dim}
      {% elsif revenue_date._is_selected or revenue_week._is_selected or dynamic_timeframe_revenue._is_selected %}
      -- remaining timeframe_picker values are Monthly, Weekly, or Daily, all of which can be aggregated
      ${mrr_in_usd_dim}
      {% else %}
        -- when no timeframe is selected, default to summing everything
        ${mrr_in_usd_dim}
      {% endif %} ;;
    description: "Sum of MRR in USD, which is revenue where is_recurring = true. If reporting_quarter/year is selected or the dynamic timeframe is selected to Quarterly/Yearly, then the MRR is from latest complete month in the granularity selected. If reporting_date/week/month is selected or the dynamic timeframe is selected to Daily/Weekly/Quarterly, then sum the MRR in the period. If no reporting/dynamic timeframe is selected, then defaults to summing the whole timeframe."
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

  measure: new_logo_revenue_usd {
    group_label: "Core Measures"
    label: "$ New Logo Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('new_logo')
      THEN ${revenue_usd} ELSE 0 END;;
    description: "All Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: cross_sell_revenue_usd {
    group_label: "Core Measures"
    label: "$ Cross-Sell Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('cross_sell')
      THEN ${revenue_usd} ELSE 0 END;;
    description: "All Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: existing_business_revenue_usd {
    group_label: "Core Measures"
    label: "$ Existing Business Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('existing_business')
      THEN ${revenue_usd} ELSE 0 END;;
    description: "All Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: new_logo_saas_revenue_usd {
    group_label: "Core Measures"
    label: "$ New Logo SaaS Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('new_logo') and ${new_revenue_type} = 'SaaS Subscription'
      THEN ${revenue_usd} ELSE 0 END;;
    description: "SaaS Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: cross_sell_saas_revenue_usd {
    group_label: "Core Measures"
    label: "$ Cross-Sell SaaS Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('cross_sell') and ${new_revenue_type} = 'SaaS Subscription'
      THEN ${revenue_usd} ELSE 0 END;;
    description: "SaaS Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: existing_business_saas_revenue_usd {
    group_label: "Core Measures"
    label: "$ Existing Business SaaS Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('existing_business') and ${new_revenue_type} = 'SaaS Subscription'
      THEN ${revenue_usd} ELSE 0 END;;
    description: "SaaS Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    drill_fields: [revenue_stream.revenue_category, revenue_stream.revenue_stream, organization.company_name, organization.company_size, revenue_in_usd]
  }

  measure: new_logo_count {
    group_label: "Core Measures"
    label: "# Organizations New"
    type: count_distinct
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('new_logo')
      THEN ${organization_id} ELSE 0 END;;
    description: "Count of all logos when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    drill_fields: [organization.company_name]
  }

  measure: cross_sell_logo_count{
    group_label: "Core Measures"
    label: "# Organizations Cross-Sell"
    type: count_distinct
    sql: CASE WHEN
       ${org_product_lifecycle_status} in ('cross_sell')
      THEN ${organization_id} ELSE 0 END;;
    description: "Count of all logos when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."

    drill_fields: [organization.company_name]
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

  measure: count_distinct_organizations {
    type: count_distinct
    description: "Number of distinct organization IDs. Not all revenue entries have organization IDs, and this depends on the individual revenue stream."
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, revenue_in_usd]
  }

  measure: avg_revenue_in_usd_per_organization {
    type: number
    value_format_name: usd
    label: "AVG Revenue In USD per Organization"
    description: "Average revenue (USD) per distinct organization. We use distinct because some organizations have multiple revenue entries."
    sql: ${revenue_in_usd} / nullif(${count_distinct_organizations}, 0) ;;
    link: {
      label: "Revenue In USD by Organization"
      url: "{{ count_distinct_organizations._link }}"
    }
  }

  measure: count_distinct_contracts {
    type:  count_distinct
    description: "Number of distinct contract IDs. Not all revenue entries have contract IDs, and this depends on the individual revenue stream."
    sql:  ${contract_id} ;;
    drill_fields: [contract_id, revenue_in_usd]
  }

  measure: avg_revenue_in_usd_per_contract {
    type: number
    value_format_name: usd
    label: "AVG Revenue In USD per Contract"
    description: "Average revenue (USD) per distinct contract. We use distinct because some contracts have multiple revenue entries."
    sql: ${revenue_in_usd} / nullif(${count_distinct_contracts}, 0) ;;
    link: {
      label: "Revenue In USD by Contract"
      url: "{{ count_distinct_contracts._link }}"
    }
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
      day_of_week,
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
    {% elsif core_dimensions_parameter._parameter_value == 'primary_product_code' %}
      ${primary_product_code}
    {% elsif core_dimensions_parameter._parameter_value == 'new_revenue_type' %}
      ${new_revenue_type}
    {% elsif core_dimensions_parameter._parameter_value == 'new_revenue_stream' %}
      ${new_revenue_stream}
    {% elsif core_dimensions_parameter._parameter_value == 'region' %}
      ${region}
    {% elsif core_dimensions_parameter._parameter_value == 'sub_region' %}
      ${sub_region}
    {% elsif core_dimensions_parameter._parameter_value == 'segment' %}
      ${segment}
    {% else %}
      NULL
    {% endif %}
    ;;
  }


  ###################################################
  #--- CUSTOM MEASURES FOR METADATA AVAILABILITY ---#
  ###################################################

  set: detail {
    fields: [
      primary_key,
      revenue_date,
      sales_revenue_date,
      revenue_stream_id,
      revenue_in_usd
    ]
  }

  set: metadata {
    fields: [
      organization_id,
      contract_id,
      invoice_id,
      team_id,
      profile_id,
      ref_id
    ]
  }

  # dimensions for filtering if an ID exists
  dimension: is_integer_organization_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${organization_id}::string)),false) ;;
  }

  dimension: is_integer_contract_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${contract_id}::string)),false) ;;
  }

  dimension: is_integer_invoice_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${invoice_id}::string)),false) ;;
  }

  dimension: is_integer_team_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${team_id}::string)),false) ;;
  }

  dimension: is_integer_profile_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${profile_id}::string)),false) ;;
  }

  dimension: is_integer_transaction_id {
    type: yesno
    hidden: yes
    sql: coalesce(is_integer(try_to_number(${ref_id}::string)),false) ;;
  }



  # organization_id
  measure: count_organization_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_organization_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: pct_count_filled_organization_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${count_organization_id}, ${count}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_organization_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_organization_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_organization_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_organization_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }



  # contract_id
  measure: count_contract_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_contract_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: pct_count_filled_contract_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_contract_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_contract_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_contract_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_contract_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_contract_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }



  # invoice_id
  measure: count_invoice_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_invoice_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: pct_count_filled_invoice_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_invoice_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_invoice_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_invoice_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_invoice_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_invoice_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }



  # team_id
  measure: count_team_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_team_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: pct_count_filled_team_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_team_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_team_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_team_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_team_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_team_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }



  # profile_id
  measure: count_profile_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_profile_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: pct_count_filled_profile_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_profile_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_profile_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_profile_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_profile_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_profile_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }



  # transaction_id
  measure: count_transaction_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_transaction_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Fact Revenue entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: pct_count_filled_transaction_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_transaction_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_transaction_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_transaction_id},${revenue_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Fact Revenue entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_transaction_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_transaction_id}, ${revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Fact Revenue entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Fact Revenue entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }



  ############################################
  #---DUMMY MEASURES - FOR DRILL DOWN SETS---#
  ############################################

  #{
  # organization_id
  measure: drill_fields_with_organization_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, organization_id, metadata*]
    filters: [is_integer_organization_id: "yes"]
  }

  measure: drill_fields_without_organization_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, organization_id, metadata*]
    filters: [is_integer_organization_id: "no"]
  }



  # contract_id
  measure: drill_fields_with_contract_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, contract_id, metadata*]
    filters: [is_integer_contract_id: "yes"]
  }

  measure: drill_fields_without_contract_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, contract_id, metadata*]
    filters: [is_integer_contract_id: "no"]
  }



  # invoice_id
  measure: drill_fields_with_invoice_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, invoice_id, metadata*]
    filters: [is_integer_invoice_id: "yes"]
  }

  measure: drill_fields_without_invoice_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, invoice_id, metadata*]
    filters: [is_integer_invoice_id: "no"]
  }



  # team_id
  measure: drill_fields_with_team_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, team_id, metadata*]
    filters: [is_integer_team_id: "yes"]
  }

  measure: drill_fields_without_team_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, team_id, metadata*]
    filters: [is_integer_team_id: "no"]
  }



  # profile_id
  measure: drill_fields_with_profile_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, profile_id, metadata*]
    filters: [is_integer_profile_id: "yes"]
  }

  measure: drill_fields_without_profile_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, profile_id, metadata*]
    filters: [is_integer_profile_id: "no"]
  }



  # transaction_id
  measure: drill_fields_with_transaction_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, ref_id, metadata*]
    filters: [is_integer_transaction_id: "yes"]
  }

  measure: drill_fields_without_transaction_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, ref_id, metadata*]
    filters: [is_integer_transaction_id: "no"]
  }

  #}
}
