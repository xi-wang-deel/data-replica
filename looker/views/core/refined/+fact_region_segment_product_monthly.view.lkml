include: "../base/fact_region_segment_product_monthly.view.lkml"

view: +fact_region_segment_product_monthly {

  parameter: dimension_selection {
    group_label: "Self Service"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Business Unit"
    type: string
    allowed_value: {value: "Region"}
    allowed_value: {value: "Sub-Region"}
    allowed_value: {value: "Segment"}
    allowed_value: {value: "Business Unit"}
    allowed_value: {value: "Primary Product"}
    allowed_value: {value: "All Dimensions"}
  }

  parameter: metric_1_selection {
    group_label: "Self Service"
    description: "Lets a user pick a primary metric to analyze"
    type: string
    allowed_value: {value: "$ SaaS Revenue"}
    allowed_value: {value: "Active Organizations"}
    allowed_value: {value: "Sales Qualified Opportunities"}
    allowed_value: {value: "$ Sales Qualified Expected MRR"}
    allowed_value: {value: "Won Opportunities"}
    allowed_value: {value: "$ Won Expected MRR"}
    allowed_value: {value: "Ramped AE"}
    allowed_value: {value: "Active AE"}
  }

  parameter: metric_2_selection {
    group_label: "Self Service"
    description: "Lets a user pick a primary metric to analyze"
    type: string
    allowed_value: {value: "$ SaaS Revenue"}
    allowed_value: {value: "Active Organizations"}
    allowed_value: {value: "Sales Qualified Opportunities"}
    allowed_value: {value: "$ Sales Qualified Expected MRR"}
    allowed_value: {value: "Won Opportunities"}
    allowed_value: {value: "$ Won Expected MRR"}
    allowed_value: {value: "Ramped AE"}
    allowed_value: {value: "Active AE"}
  }

  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
    allowed_value: {value: "Yearly"}
  }


  dimension: selected_dimension {
    group_label: "Self Service"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter dimension_selection %} = 'Region' then  ${region}
        when {% parameter dimension_selection %} = 'Sub-Region' then ${sub_region}
        when {% parameter dimension_selection %} = 'Segment' then ${segment}
        when {% parameter dimension_selection %} = 'Business Unit' then  ${business_unit}
        when {% parameter dimension_selection %} = 'Primary Product' then ${primary_product_code}
        else null
      end ;;
  }

  measure: metric_1 {
    group_label: "Self Service"
    description: "Dynamic primary metric, to be used for self-service"
    type: number
    sql:
      case
        when {% parameter metric_1_selection %} = '$ SaaS Revenue' then  ${saas_revenue_usd}
        when {% parameter metric_1_selection %} = 'Active Organizations' then ${active_organizations}
        when {% parameter metric_1_selection %} = 'Sales Qualified Opportunities' then ${opportunities_sales_qualified}
        when {% parameter metric_1_selection %} = '$ Sales Qualified Expected MRR' then ${expected_mrr_sales_qualified}
        when {% parameter metric_1_selection %} = 'Won Opportunities' then ${opportunities_won}
        when {% parameter metric_1_selection %} = '$ Won Expected MRR' then ${expected_mrr_won}
        when {% parameter metric_1_selection %} = 'Ramped AE' then ${ae_ramped}
        when {% parameter metric_1_selection %} = 'Active AE' then ${ae_active}
      end ;;
  }

  measure: metric_2 {
    group_label: "Self Service"
    description: "Dynamic primary metric, to be used for self-service"
    type: number
    sql:
      case
        when {% parameter metric_2_selection %} = '$ SaaS Revenue' then  ${saas_revenue_usd}
        when {% parameter metric_2_selection %} = 'Active Organizations' then ${active_organizations}
        when {% parameter metric_2_selection %} = 'Sales Qualified Opportunities' then ${opportunities_sales_qualified}
        when {% parameter metric_2_selection %} = '$ Sales Qualified Expected MRR' then ${expected_mrr_sales_qualified}
        when {% parameter metric_2_selection %} = 'Won Opportunities' then ${opportunities_won}
        when {% parameter metric_2_selection %} = '$ Won Expected MRR' then ${expected_mrr_won}
        when {% parameter metric_2_selection %} = 'Ramped AE' then ${ae_ramped}
        when {% parameter metric_2_selection %} = 'Active AE' then ${ae_active}
      end ;;
  }

  dimension: has_product {
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered or business_unit._is_selected or business_unit._is_filtered
       or (selected_dimension._is_selected and (dimension_selection._parameter_value == "'Primary Product'" or dimension_selection._parameter_value == "'Business Unit'"))
           %}
          true
        {% else %}
          false
        {% endif %} ;;
  }

  dimension: default_value {
    hidden: yes
    type: string
    sql: {% if region._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Region'") %}
      'no_region_attributed'
    {% elsif sub_region._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Sub-Region'") %}
      'no_sub_region_attributed'
    {% elsif segment._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Segment'") %}
      'no_segment_attributed'
    {% elsif business_unit._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Business Unit'") %}
      'no_business_unit_attributed'
    {% elsif primary_product_code._is_selected or (selected_dimension._is_selected and dimension_selection._parameter_value == "'Primary Product'") %}
      'no_primary_product_attributed'
    {% else %}
      'no_dimension_selected'
    {% endif %} ;;
    description: "This field stores the default values for each of our main dims, can be used for excluding default values as a dashboard filter"
  }

  dimension: exclude_unattributed {
    type: yesno
    sql: ${region} != ${default_value}
          and ${sub_region} != ${default_value}
          and ${segment} != ${default_value}
          and ${business_unit} != ${default_value}
          and ${primary_product_code} != ${default_value} ;;
    description: "Set to Yes to exclude default values, e.g. 'no_region_attributed'"
  }

  dimension: date_granularity_dynamic {
    group_label: "Dynamic Dimensions"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label: "{%
    if date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Monthly' %}Months{%
    else %}Date Granularity Dynamic{%
    endif %}"
    sql:
    {% if date_granularity_param._parameter_value == 'Monthly' %}
      ${reporting_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${reporting_quarter}
    {% elsif date_granularity_param._parameter_value == 'Yearly' %}
      ${reporting_year}
    {% else %}
      ${reporting_month}
    {% endif %} ;;
  }



# Non additive measures   ((product_selection._parameter_value == "'Business Unit'" or product_selection._parameter_value == "'Primary Product'")

  measure: accounts_marketing_qualified {
    group_label: "Prospecting"
    label: "# Accounts Marketing Qualified"
    type: number
    sql: case when ${has_product} then ${accounts_marketing_qualified_non_additive}
      else ${fact_region_segment_monthly.accounts_marketing_qualified} end ;;
    description: "Number of Marketing Qualified accounts, who have shown interest in Deel by interacting with our advertising program"
  }

  measure: accounts_sales_ready {
    group_label: "Prospecting"
    label: "# Accounts Sales Ready"
    type: number
    sql: case when ${has_product} then ${accounts_sales_ready_non_additive}
      else ${fact_region_segment_monthly.accounts_sales_ready} end ;;
    description: "Number of accounts deemed ready for our Sales team to start working"
  }

  measure: accounts_sales_working {
    group_label: "Prospecting"
    label: "# Accounts Sales Working"
    type: number
    sql: case when ${has_product} then ${accounts_sales_working_non_additive}
      else ${fact_region_segment_monthly.accounts_sales_working} end ;;
    description: "Number of accounts our Sales team has begun working on"
  }

  measure: opportunities_won {
    group_label: "Opportunities"
    label: "# Opportunities Won"
    type: number
    sql: case when ${has_product} then ${opportunities_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_won} end ;;
    description: "Opportunities with a Won Date in the observed timeframe"
  }

  measure: opportunities_decided {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_decided_non_additive}
      else ${fact_region_segment_monthly.opportunities_decided} end ;;
    description: "Number of Decided opportunities"
  }

  measure: opportunities_new_logo_decided {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_decided_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_decided} end ;;
    description: "Number of Decided new business opportunities"
  }

  measure: opportunities_expansion_decided {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_decided_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_decided} end ;;
    description: "Number of Decided new business opportunities"
  }

  measure: opportunities_cross_sell_decided {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_decided_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_decided} end ;;
    description: "Number of Decided new business opportunities"
  }

  measure: opportunities_sales_qualified {
    group_label: "Opportunities"
    label: "# Opportunities Sales Qualified"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sales_qualified} end ;;
    description: "Opportunities with a Sales Qualified date in the observed timeframe. "
  }

  measure: opportunities_cross_sell_won {
    group_label: "Opportunities"
    label: "# xSell Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_won} end ;;
    description: "Number of Cross-sell opportunities that have been Won by our sales team. Cross-sell in this context refers to a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product"
  }

  measure: opportunities_cross_sell_sales_qualified {
    group_label: "Opportunities"
    label: "# xSell SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_sales_qualified} end ;;
    description: "Number of Cross-sell opportunities with a Sales Qualified date in the observed timeframe. Cross-sell in this context refers to a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product"
  }

  measure: opportunities_new_logo_ae_won {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo Opps Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_ae_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_ae_won} end ;;
    description: "Number of New Business opportunities that have been Won, qualified by our AE horseman"
  }

  measure: opportunities_new_logo_ae_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo SQO - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_ae_sales_qualified} end ;;
    description: "Number of New Business opportunities that were Sales Qualified by Outbound-AEs in the observed timeframe"
  }

  measure: opportunities_new_logo_marketing_won {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo Opps Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_marketing_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_marketing_won} end ;;
    description: "Number of Won New Business opportunities that have been sourced by our marketing horseman"
  }

  measure: opportunities_new_logo_marketing_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo SQO - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_marketing_sales_qualified} end ;;
    description: "Opportunities that were Sales Qualified by Marketing in the observed timeframe"
  }

  measure: opportunities_new_logo_won {
    group_label: "Opportunities"
    label: "# New Logo Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_won} end ;;
    description: "New Business Opportunities with a Won Date in the observed timeframe. New Business is based on the opportunity type in Salesforce."
  }

  measure: opportunities_new_logo_sales_qualified {
    group_label: "Opportunities"
    label: "# New Logo SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_sales_qualified} end ;;
    description: "New Business Opportunities with a Sales Qualified Date in the observed timeframe. New Business is based on the opportunity type in Salesforce"
  }

  measure: opportunities_new_logo_partner_won {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo Opps Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_partner_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_partner_won} end ;;
    description: "Number of Won opportunities that have been sourced by our partner horseman"
  }

  measure: opportunities_new_logo_partner_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo SQO - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_partner_sales_qualified} end ;;
    description: "Number of New Business opportunities sales qualified by our partner horseman lead sources "
  }

  measure: opportunities_new_logo_sdr_won {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo Opps Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_sdr_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_sdr_won} end ;;
    description: "Number of Won New Business opportunities that have been sourced by our SDR horseman"
  }

  measure: opportunities_new_logo_sdr_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# New Logo SQO - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_sdr_sales_qualified} end ;;
    description: "Number of New Business Opportunities that were Sales Qualified by Outbound-SDRs in the observed timeframe"
  }

  measure: opportunities_expansion_won {
    group_label: "Opportunities"
    label: "# Expansion Opps Won"
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_won} end ;;
    description: "Expansion opportunities that have a Won Date in the observed timeframe. expansion in this context means that the account has had a previous Won opportunity for the same primary product"
  }

  measure: opportunities_expansion_sales_qualified {
    group_label: "Opportunities"
    label: "# Expansion SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_sales_qualified} end ;;
    description: "Expansion Opportunities with a Sales Qualified Date in the observed timeframe. expansion in this context means that the account has had a previous Won opportunity for the same primary product"
  }

  measure: saas_revenue_usd_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${saas_revenue_usd_12m_non_additive}
      else ${fact_region_segment_monthly.saas_revenue_usd_12m} end ;;
    description: "Total amount of SaaS revenue 12 months ago from the reporting month, measured in USD. "
  }

  measure: saas_revenue_usd_0m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${saas_revenue_usd_0m_non_additive}
      else ${fact_region_segment_monthly.saas_revenue_usd_0m} end ;;
    description: "Total amount of SaaS revenue at the reporting month, measured in USD. This value is relevant for Net Revenue Retention (NRR) calculation."
  }

  measure: least_saas_revenue_usd_0m_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${least_saas_revenue_usd_0m_12m_non_additive}
      else ${fact_region_segment_monthly.least_saas_revenue_usd_0m_12m} end ;;
    description: "Least total amount of SaaS revenue between the reporting month and 12 months ago, measured in USD. This value is relevant for Gross Revenue Retention (GRR) calculation."
  }

  measure: revenue_usd_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${revenue_usd_12m_non_additive}
      else ${fact_region_segment_monthly.revenue_usd_12m} end ;;
    description: "Total amount of all revenue 12 months ago from the reporting month, measured in USD. "
  }

  measure: revenue_usd_0m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${revenue_usd_0m_non_additive}
      else ${fact_region_segment_monthly.revenue_usd_0m} end ;;
    description: "Total amount of revenue at the reporting month, measured in USD. This value is relevant for Net Revenue Retention (NRR) - All Revenue calculation."
  }

  measure: least_revenue_usd_0m_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${least_revenue_usd_0m_12m_non_additive}
      else ${fact_region_segment_monthly.least_revenue_usd_0m_12m} end ;;
    description: "Least total amount of revenue between the reporting month and 12 months ago, measured in USD. This value is relevant for Gross Revenue Retention (GRR) - All Revenue calculation."
  }

  measure: mrr_expanded_yoy {
    group_label: "Retention"
    label: "$ MRR Expanded YoY"
    description: "Sum of total MRR expanded from existing products on a 12-month window"
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_expanded_yoy_non_additive}
      else ${fact_region_segment_monthly.mrr_expanded_yoy} end ;;
  }

  measure: mrr_contracted_yoy {
    group_label: "Retention"
    label: "$ MRR Contracted YoY"
    description: "Sum of total MRR Contracted from existing products on a 12-month window"
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_contracted_yoy_non_additive}
      else ${fact_region_segment_monthly.mrr_contracted_yoy} end ;;
  }

  measure: mrr_churned_yoy {
    group_label: "Retention"
    label: "$ MRR Churned YoY"
    description: "Sum of total MRR Churned from organizations that were generating SaaS revenue 12 months before "
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_churned_yoy_non_additive}
      else ${fact_region_segment_monthly.mrr_churned_yoy} end ;;
  }

  measure: mrr_cross_sell_yoy {
    group_label: "Retention"
    label: "$ MRR Cross-Sell YoY"
    description: "Sum of total MRR increased from new products on existing clients on a 12-month window. Will be empty if Product or Business Unit is selected/filtered."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then null
      else ${fact_region_segment_monthly.mrr_cross_sell_yoy} end ;;
  }

  measure: mrr_new_mom {
    group_label: "Retention"
    label: "$ MRR New MoM"
    description: "Sum of total MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_new_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_new_mom} end ;;
  }

  measure: mrr_expanded_mom {
    group_label: "Retention"
    label: "$ MRR Expanded MoM"
    description: "Sum of total MRR expansion among existing customers compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_expanded_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_expanded_mom} end ;;
  }

  measure: mrr_contracted_mom {
    group_label: "Retention"
    label: "$ MRR Contracted MoM"
    description: "Sum of total MRR reduction from current customers compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_contracted_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_contracted_mom} end ;;
  }

  measure: mrr_at_risk_mom {
    group_label: "Retention"
    label: "$ MRR at Risk MoM"
    description: "Sum of total MRR flagged as at risk, indicating revenue from orgs at risk compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_at_risk_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_at_risk_mom} end ;;
  }

  measure: mrr_returned_mom {
    group_label: "Retention"
    label: "$ MRR Returned MoM"
    description: "Sum of total MRR returned, reflecting revenue from organizations that returned to active SaaS this month after previously being at risk."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_returned_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_returned_mom} end ;;
  }

  measure: mrr_won_back_mom {
    group_label: "Retention"
    label: "$ MRR Won Back MoM"
    description: "Sum of total MRR regained from won-back organizations, compared to the previous month."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_won_back_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_won_back_mom} end ;;
  }

  measure: mrr_churned_mom {
    group_label: "Retention"
    label: "$ MRR Churned MoM"
    description: "Sum of total MRR Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${mrr_churned_mom_non_additive}
      else ${fact_region_segment_monthly.mrr_churned_mom} end ;;
  }

  measure: orgs_churning_end_of_month_orgs_above_500_usd {
    label: "# Churned Orgs (> $500)"
    group_label: "Organizations"
    type: number
    sql: case when ${has_product} then ${products_churning_end_of_month_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_churning_end_of_month_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
  }

  measure: orgs_active_start_of_month_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_active_start_of_month_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_active_start_of_month_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which are active at the start of the reporting month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).) They might not remain active until the end of the reporting month. This count is important for comparison between start and end of the reporting month in churn calculations."
  }

  measure: orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_churned_end_of_month_after_active_12m_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which are churned at the end of the reporting month and were active 12 months ago, i.e. they have churned within previous 12 months from the reporting month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
  }

  measure: orgs_active_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_active_12m_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_active_12m_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which were active 12 months ago from the reporting month.(Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
  }

  measure: orgs_churned_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_churned_in_next_12m_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_churned_in_next_12m_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month and remain churned in the next 12 months. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
  }

  measure: orgs_won_back_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_won_back_in_next_12m_orgs_above_500_usd}
      else ${fact_region_segment_monthly.orgs_won_back_in_next_12m_orgs_above_500_usd} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month and are won back in the next 12 months. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
  }

  measure: orgs_churning_end_of_month {
    label: "# Churned Orgs"
    group_label: "Organizations"
    type: number
    sql: case when ${has_product} then ${products_churning_end_of_month}
      else ${fact_region_segment_monthly.orgs_churning_end_of_month} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month."
  }

  measure: orgs_active_start_of_month {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_active_start_of_month}
      else ${fact_region_segment_monthly.orgs_active_start_of_month} end ;;
    description: "Number of organizations/products which are active at the start of the reporting month. They might not remain active until the end of the reporting month. This count is important for comparison between start and end of the reporting month in churn calculations."
  }

  measure: orgs_churned_end_of_month_after_active_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_churned_end_of_month_after_active_12m}
      else ${fact_region_segment_monthly.orgs_churned_end_of_month_after_active_12m} end ;;
    description: "Number of organizations/products which are churned at the end of the reporting month and were active 12 months ago, i.e. they have churned within previous 12 months from the reporting month."
  }

  measure: orgs_active_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_active_12m}
      else ${fact_region_segment_monthly.orgs_active_12m} end ;;
    description: "Number of organizations/products which were active 12 months ago from the reporting month."
  }

  measure: orgs_churned_in_next_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_churned_in_next_12m}
      else ${fact_region_segment_monthly.orgs_churned_in_next_12m} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month and remain churned in the next 12 months."
  }

  measure: orgs_won_back_in_next_12m {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${products_won_back_in_next_12m}
      else ${fact_region_segment_monthly.orgs_won_back_in_next_12m} end ;;
    description: "Number of organizations/products which are churning at the end of the reporting month and are won back in the next 12 months."
  }
  # Ratios

  measure: mqa_to_sra {
    group_label: "Pipeline Ratios"
    label: "Ratio MQA to SRA"
    type: number
    sql: ${accounts_sales_ready} / nullif(${accounts_marketing_qualified}, 0)  ;;
    description: "Ratio of Sales Ready Accounts to Marketing Qualified Accounts. Helps understand the rough % of MQAs that turn into SRAs. Note, this is an approximation of conversion rate of MQA to SRA, but not a cohort analysis."
    value_format_name: percent_1
  }

  measure: sra_to_swa {
    group_label: "Pipeline Ratios"
    label: "Ratio - SRA to SWA"
    type: number
    sql: ${accounts_sales_working} / nullif(${accounts_sales_ready}, 0)  ;;
    description: "Ratio of Sales Ready Accounts to Sales Working Accounts. Helps identify the what % of SRAs get worked on. "
    value_format_name: percent_1
  }

  measure: swa_to_new_logo_sqo {
    group_label: "Pipeline Ratios"
    label: "Ratio - New Logo SWA to SQO"
    type: number
    sql: ${opportunities_new_logo_sales_qualified} / nullif(${accounts_sales_working}, 0)  ;;
    description: "Ratio fo Sales Working Accounts to New Logo SQOs. Helps identifiy the quality of the Leads that are being worked on "
    value_format_name: percent_1
  }

  measure: opportunity_win_rate {
    group_label: "Pipeline Ratios"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${opportunities_won} / nullif(${opportunities_decided}, 0)  ;;
    description: "% of Opps that where Won in the observed timeframe. "
    value_format_name: percent_1
  }

  measure: opportunity_new_logo_win_rate {
    group_label: "Pipeline Ratios"
    label: "% New Logo Win Rate"
    type: number
    sql: ${opportunities_new_logo_won} / nullif(${opportunities_new_logo_decided}, 0)  ;;
    description: "% of New Logo Opp that where Won in the observed timeframe"
    value_format_name: percent_1
  }

  measure: opportunity_expansion_win_rate {
    group_label: "Pipeline Ratios"
    label: "% Expansion Win Rate"
    type: number
    sql: ${opportunities_expansion_won} / nullif(${opportunities_expansion_decided}, 0)  ;;
    description: "% of expansion Opps that where Won in the observed timeframe"
    value_format_name: percent_1
  }

  measure: opportunity_cross_sell_win_rate {
    group_label: "Pipeline Ratios"
    label: "% x-Sell Win Rate"
    type: number
    sql: ${opportunities_cross_sell_won} / nullif(${opportunities_cross_sell_decided}, 0)  ;;
    description: "% of Cross-Sell Opps that where Won in the observed timeframe"
    value_format_name: percent_1
  }

  measure: mrr_new_logo_cw_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "$ New Logo eMRR CW per Ramped AE"
    type: number
    sql: ${expected_mrr_new_logo_won} / nullif(${ae_ramped}, 0)  ;;
    description: "Expected Won MRR for new business opportunities / # Ramped AE"
    value_format_name: usd_0
  }

  measure: opportunities_new_logo_cw_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "# New Logo Opps CW per Ramped AE"
    type: number
    sql: ${opportunities_new_logo_won} / nullif(${ae_ramped}, 0)  ;;
    description: "Opportunities Won for new business opportunities / # Ramped AE"
    value_format_name: decimal_1
  }

  measure: mrr_existing_business_cw_per_ramped_gwc {
    group_label: "Sales Ratios"
    label: "$ ExistingBiz eMRR CW per Ramped GWC"
    type: number
    sql: (${expected_mrr_cross_sell_won} + ${expected_mrr_expansion_won}) / nullif(${ae_ramped}, 0)  ;;
    description: "Expected Won MRR for existing business opportunities / # Ramped GWC"
    value_format_name: usd_0
  }

  measure: opportunities_existing_business_cw_per_ramped_gwc {
    group_label: "Sales Ratios"
    label: "# ExistingBiz Opps CW per Ramped GWC"
    type: number
    sql: (${opportunities_cross_sell_won} + ${opportunities_expansion_won}) / nullif(${ae_ramped}, 0)  ;;
    description: "Opportunities Won for existing business opportunities / # Ramped GWC"
    value_format_name: decimal_1
  }

  measure: active_organizations {
    group_label: "Organizations"
    label: "# Active Organizations"
    type: number
    sql: case when ${has_product} then ${active_organizations_non_additive}
      else ${fact_region_segment_monthly.active_organizations} end ;;
    description: "Distinct count of organizations with their first issued invoice where revenue_type = 'SaaS Subscription' in the observed time-frame"
  }

  measure: rev_contributing_organizations {
    group_label: "Organizations"
    label: "# Revenue Contributing Organizations"
    type: number
    sql: case when ${has_product} then ${rev_contributing_organizations_non_additive}
      else ${fact_region_segment_monthly.rev_contributing_organizations} end ;;
    description: "Unique organizations with at least one contract contributing revenue in the observed timeframe"
  }

  measure: payable_organizations {
    group_label: "Organizations"
    label: "# Payable Organizations"
    type: number
    sql: case when ${has_product} then ${payable_organizations_non_additive}
      else ${fact_region_segment_monthly.payable_organizations} end ;;
    description: "Distinct count of organizations that had at least one issued invoice in a given month in the paid and processing statuses. This excludes Deposits and Order Forms"
  }

  measure: new_organizations {
    group_label: "Organizations"
    label: "# New Organizations"
    type: number
    sql: case when ${has_product} then ${new_organizations_non_additive}
      else ${fact_region_segment_monthly.new_organizations} end ;;
    description: "Distinct count of organizations with their first issued invoice where revenue_type = 'SaaS Subscription' in the observed time-frame"
  }

  measure: cross_sell_organizations {
    group_label: "Organizations"
    label: "# Cross-Sell Organizations"
    type: number
    sql: case when ${has_product} then ${cross_sell_organizations_non_additive}
      else ${fact_region_segment_monthly.cross_sell_organizations} end ;;
    description: "Distinct count of organizations with their first issued invoice where revenue_type = 'SaaS Subscription' in the observed time-frame"
  }

  measure: opportunities_new_logo_sales_qualified_target {
    group_label: "Targets"
    label: "# Opps New Logo Sales Qualified Target"
    type: number
    sql: case when ${has_product} then ${opportunities_new_logo_sales_qualified_target_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_logo_sales_qualified_target} end ;;
    description: "Target for new logo opps sales qualified in the observed timeframe"
    value_format_name: decimal_0
  }

  measure: opportunities_cross_sell_sales_qualified_target {
    group_label: "Targets"
    label: "# Opps Sales Qualified Target - xSell"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_sales_qualified_target_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_sales_qualified_target} end ;;
    description: "Target for cross-sell opps sales qualified in the observed timeframe"
    value_format_name: decimal_0
  }

  measure: organizations_new_logo_target {
    group_label: "Targets"
    label: "# Organizations Target - New Logo"
    type: number
    sql: case when ${has_product} then ${organizations_new_logo_target_non_additive}
      else ${fact_region_segment_monthly.organizations_new_logo_target} end ;;
    description: "Target for new logo orgs in the observed timeframe"
  }

  measure: organizations_cross_sell_target {
    group_label: "Targets"
    label: "# Organizations Target - Cross-Sell"
    type: number
    sql: case when ${has_product} then ${organizations_cross_sell_target_non_additive}
      else ${fact_region_segment_monthly.organizations_cross_sell_target} end ;;
    description: "Target for cross-sell orgs in the observed timeframe"
  }

  measure: website_sessions {
    group_label: "Website Sessions"
    label: "# Website Sessions"
    type: number
    sql: case when ${has_product} then ${website_sessions_non_additive}
      else ${fact_region_segment_monthly.website_sessions} end ;;
    description: "Number of sessions on Deel's website (incl both logged in and non-logged in users)"
  }

  measure: user_sessions {
    group_label: "Website Sessions"
    label: "# User Sessions"
    type: number
    sql: case when ${has_product} then ${user_sessions_non_additive}
      else ${fact_region_segment_monthly.user_sessions} end ;;
    description: "Number of sessions on Deel's website by logged-in users"
  }

  measure: mobile_app_sessions {
    group_label: "Website Sessions"
    label: "# Mobile App Sessions"
    type: number
    sql: case when ${has_product} then ${mobile_app_sessions_non_additive}
      else ${fact_region_segment_monthly.mobile_app_sessions} end ;;
    description: "Number of sessions on Deel's mobile apps (iOS, Android)"
  }

  measure: demo_booked_sessions {
    group_label: "Website Sessions"
    label: "# Sessions - Demo Booked"
    type: number
    sql: case when ${has_product} then ${demo_booked_sessions_non_additive}
      else ${fact_region_segment_monthly.demo_booked_sessions} end ;;
    description: "Number of sessions where the user booked a demo)"
  }

  measure: call_booked_sessions {
    group_label: "Website Sessions"
    label: "# Sessions - Call Booked"
    type: number
    sql: case when ${has_product} then ${call_booked_sessions_non_additive}
      else ${fact_region_segment_monthly.call_booked_sessions} end ;;
    description: "Number of sessions where the user booked a call)"
  }

  measure: resource_download_sessions {
    group_label: "Website Sessions"
    label: "# Sessions - Resource Downloaded"
    type: number
    sql: case when ${has_product} then ${resource_download_sessions_non_additive}
      else ${fact_region_segment_monthly.resource_download_sessions} end ;;
    description: "Number of sessions where the user downloaded a resource)"
  }

  measure: demo_booked_rate {
    group_label: "Website Sessions"
    label: "% Demo Booked Rate"
    type: number
    sql: ${demo_booked_sessions} / nullif(${website_sessions}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of all website sessions where the user booked a demo"
  }

  measure: call_booked_rate {
    group_label: "Website Sessions"
    label: "% Call Booked Rate"
    type: number
    sql: ${call_booked_sessions} / nullif(${website_sessions}, 0) ;;
    description: "Percentage of all website sessions where the user booked a call"
    value_format_name: percent_1
  }

  measure: resource_download_rate {
    group_label: "Website Sessions"
    label: "% Resource Download Rate"
    type: number
    sql: ${resource_download_sessions} / nullif(${website_sessions}, 0) ;;
    description: "Percentage of all website sessions where the user downloaded a resource"
    value_format_name: percent_1
  }

  measure: opportunity_sales_qualified_ae_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "# New Logo SQO - Outbound AE per Ramped AE"
    type: number
    sql: ${opportunities_new_logo_ae_sales_qualified} / nullif(${ae_ramped}, 0)  ;;
    description: "Number of AE SQOs / # Ramped AE"
    value_format_name: decimal_1
  }

  measure: opportunity_sales_qualified_sdr_per_ramped_sdr {
    group_label: "Sales Ratios"
    label: "# New Logo SQO - Outbound SDR per Ramped SDR"
    type: number
    sql: ${opportunities_new_logo_sdr_sales_qualified} / nullif(${sdr_ramped}, 0)  ;;
    description: "Number of SDR SQOs / # Ramped SDR"
    value_format_name: decimal_1
  }

  measure: expected_mrr_sales_qualified_ae_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "$ New Logo eMRR SQ - AE per Ramped AE"
    type: number
    sql: ${expected_mrr_new_logo_ae_sales_qualified} / nullif(${ae_ramped}, 0)  ;;
    description: "$ Expected MRR for AE SQOs / # Ramped AE"
    value_format_name: usd_0
  }

  measure: expected_mrr_sales_qualified_sdr_per_ramped_sdr {
    group_label: "Sales Ratios"
    label: "$ New Logo eMRR SQ - SDR per Ramped SDR"
    type: number
    sql: ${expected_mrr_new_logo_sdr_sales_qualified} / nullif(${sdr_ramped}, 0)  ;;
    description: "$ Expected MRR for SDR SQOs / # Ramped SDR"
    value_format_name: usd_0
  }

  measure: expected_mrr_per_won_opportunity {
    group_label: "Sales Ratios"
    label: "Avg Deal Size ($ MRR)"
    type: number
    sql: ${expected_mrr_won} / nullif(${opportunities_won}, 0)  ;;
    description: "$ Expected MRR of Won Opportunities"
    value_format_name: usd_0
  }

  measure: expected_mrr_per_won_new_logo_opportunity {
    group_label: "Sales Ratios"
    label: "Avg New Business Deal Size ($ eMRR)"
    type: number
    sql: ${expected_mrr_new_logo_won} / nullif(${opportunities_new_logo_won}, 0)  ;;
    description: "$ Expected MRR of Won New Business Opportunities"
    value_format_name: usd_0
  }

  measure: expected_mrr_per_won_cross_sell_opportunity {
    group_label: "Sales Ratios"
    label: "Avg Cross Sell Deal Size ($ eMRR)"
    type: number
    sql: ${expected_mrr_cross_sell_won} / nullif(${opportunities_cross_sell_won}, 0)  ;;
    description: "$ Expected MRR of Won Cross Sell Opportunities"
    value_format_name: usd_0
  }

  measure: expected_mrr_per_won_expansion_opportunity {
    group_label: "Sales Ratios"
    label: "Avg Expansion Deal Size ($ eMRR)"
    type: number
    sql: ${expected_mrr_expansion_won} / nullif(${opportunities_expansion_won}, 0)  ;;
    description: "$ Expected MRR of Won Expansion Opportunities"
    value_format_name: usd_0
  }

  measure: saas_revenue_per_active_contract {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Active Contract"
    type: number
    sql: ${saas_revenue_usd} / nullif(${contracts_active}, 0)  ;;
    description: "SaaS Revenue per Active Contract in the observed timeframe"
    value_format_name: usd_0
  }

  measure: saas_revenue_per_revenue_generating_contract {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Rev Generating Contract"
    type: number
    sql: ${saas_revenue_usd} / nullif(${contracts_generating_revenue}, 0)  ;;
    description: "SaaS Revenue per Revenue Generating Contract in the observed timeframe"
    value_format_name: usd_0
  }

  measure: saas_revenue_per_active_organization {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Active Organization"
    type: number
    sql: ${saas_revenue_usd} / nullif(${active_organizations}, 0)  ;;
    description: "SaaS Revenue per Active Organization in the observed timeframe"
    value_format_name: usd_0
  }

  measure: net_revenue_retention {
    group_label: "Retention Ratios"
    label: "% Net Revenue Retention (NRR) - SaaS Revenue"
    type: number
    sql: ${saas_revenue_usd_0m} / nullif(${saas_revenue_usd_12m}, 0)  ;;
    description: "Net revenue retention (NRR) is calculated by comparing the saas revenue at the start of a period with the saas revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: net_revenue_retention_all_revenue {
    group_label: "Retention Ratios"
    label: "% Net Revenue Retention (NRR) - All Revenue"
    type: number
    sql: ${revenue_usd_0m} / nullif(${revenue_usd_12m}, 0)  ;;
    description: "Net revenue retention (NRR) - All Revenue is calculated by comparing (all) revenue at the start of a period with (all) revenue at the end of that period. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: gross_revenue_retention {
    group_label: "Retention Ratios"
    label: "% Gross Revenue Retention (GRR) - SaaS Revenue"
    type: number
    sql: ${least_saas_revenue_usd_0m_12m} / nullif(${saas_revenue_usd_12m}, 0)  ;;
    description: "Gross retention rate (GRR) is calculated by dividing the amount of SaaS revenue retained from existing customers over a specific period by the total SaaS revenue at the start of that period, excluding any upsells or expansions. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: gross_revenue_retention_all_revenue {
    group_label: "Retention Ratios"
    label: "% Gross Revenue Retention (GRR) - All Revenue"
    type: number
    sql: ${least_revenue_usd_0m_12m} / nullif(${revenue_usd_12m}, 0)  ;;
    description: "Gross retention rate (GRR) is calculated by dividing the amount of (all) revenue retained from existing customers over a specific period by the total (all) revenue at the start of that period, excluding any upsells or expansions. As our standard version, we use a 12-month window for comparison."
    value_format_name: percent_1
  }

  measure: perc_mrr_expanded_yoy {
    group_label: "Retention"
    label: "% MRR Expanded YoY"
    type: number
    sql: ${mrr_expanded_yoy} / ${saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Expansion of existing products"
    value_format_name: percent_1
  }

  measure: perc_mrr_contracted_yoy {
    group_label: "Retention"
    label: "% MRR Contracted YoY"
    type: number
    sql: -${mrr_contracted_yoy} / ${saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Contraction of existing products"
    value_format_name: percent_1
  }

  measure: perc_mrr_churned_yoy {
    group_label: "Retention"
    label: "% MRR Churned YoY"
    type: number
    sql: -${mrr_churned_yoy} / ${saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to Churned organizations"
    value_format_name: percent_1
  }

  measure: perc_mrr_cross_sell_yoy {
    group_label: "Retention"
    label: "% MRR Cross-Sell YoY"
    type: number
    sql: ${mrr_cross_sell_yoy} / ${saas_revenue_usd_12m}  ;;
    description: "Percentage of NRR variance attributed to new Products from existing organizations"
    value_format_name: percent_1
  }

  measure: churn_mom {
    group_label: "Retention Ratios"
    label: "% Churn - Month-over-month (Customers above $500)"
    type: number
    sql: ${orgs_churning_end_of_month_orgs_above_500_usd} / nullif(${orgs_active_start_of_month_orgs_above_500_usd}, 0) ;;
    description: " Month-over-month (MoM) churn is calculated by dividing the number of customers lost during a month by the number of customers at the start of that month. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: churn_yoy {
    group_label: "Retention Ratios"
    label: "% Churn - Year-over-year (Customers above $500)"
    type: number
    sql: ${orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd} / nullif(${orgs_active_12m_orgs_above_500_usd}, 0) ;;
    description: "Year-over-year (YoY) churn is calculated by dividing the number of customers lost over the year (given the same set of customers) by the number of customers at the start of the year. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: churn_definitive {
    group_label: "Retention Ratios"
    label: "% Churn - Definitive (Customers above $500)"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_churned_in_next_12m_orgs_above_500_usd}/nullif(${orgs_active_start_of_month_orgs_above_500_usd},0), null) ;;
    description: "Definitive churn is calculated by dividing the number of customers lost during the reporting month and who have remained churned in the next 12 months, by the number of customers at the start of the month. Churn = the most recent SaaS revenue is prior to 2 months from the current month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: win_back_rate {
    group_label: "Retention Ratios"
    label: "% Win-Back Rate (Customers above $500)"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_won_back_in_next_12m_orgs_above_500_usd}/nullif(${orgs_churning_end_of_month_orgs_above_500_usd},0), null) ;;
    description: "The win-back rate is calculated by dividing the number of customers lost during the reporting month and who are won back in the next 12 months, by the number of customers lost during the reporting month. (Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).)"
    value_format_name: percent_1
  }

  measure: churn_mom_all_orgs {
    group_label: "Retention Ratios"
    label: "% Churn - Month-over-month"
    type: number
    sql: ${orgs_churning_end_of_month} / nullif(${orgs_active_start_of_month}, 0) ;;
    description: " Month-over-month (MoM) churn is calculated by dividing the number of customers lost during a month by the number of customers at the start of that month. Churn = the most recent SaaS revenue is prior to 2 months from the current month."
    value_format_name: percent_1
  }

  measure: churn_yoy_all_orgs {
    group_label: "Retention Ratios"
    label: "% Churn - Year-over-year"
    type: number
    sql: ${orgs_churned_end_of_month_after_active_12m} / nullif(${orgs_active_12m}, 0) ;;
    description: "Year-over-year (YoY) churn is calculated by dividing the number of customers lost over the year (given the same set of customers) by the number of customers at the start of the year. Churn = the most recent SaaS revenue is prior to 2 months from the current month."
    value_format_name: percent_1
  }

  measure: churn_definitive_all_orgs {
    group_label: "Retention Ratios"
    label: "% Churn - Definitive"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_churned_in_next_12m}/nullif(${orgs_active_start_of_month},0), null) ;;
    description: "Definitive churn is calculated by dividing the number of customers lost during the reporting month and who have remained churned in the next 12 months, by the number of customers at the start of the month. Churn = the most recent SaaS revenue is prior to 2 months from the current month."
    value_format_name: percent_1
  }

  measure: win_back_rate_all_orgs {
    group_label: "Retention Ratios"
    label: "% Win-Back Rate"
    type: number
    sql: iff(max(${month_diff_reporting_month_to_current_month}) >12, ${orgs_won_back_in_next_12m}/nullif(${orgs_churning_end_of_month},0), null) ;;
    description: "The win-back rate is calculated by dividing the number of customers lost during the reporting month and who are won back in the next 12 months, by the number of customers lost during the reporting month."
    value_format_name: percent_1
  }

  measure: new_commit_acv {
    group_label: "Order Forms"
    label: "$ New Commit ACV"
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${new_commit_acv_non_additive}
      else ${fact_region_segment_monthly.new_commit_acv} end ;;
  }

  measure: renewal_acv {
    group_label: "Order Forms"
    label: "$ Renewal ACV"
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    type: number
    value_format_name: currency_value_format
    sql: case when ${has_product} then ${renewal_acv_non_additive}
      else ${fact_region_segment_monthly.renewal_acv} end ;;
  }


}
