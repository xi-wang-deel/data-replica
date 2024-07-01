include: "/looker/views/dbt_core/base/fact_region_segment_product_monthly.view.lkml"

view: +fact_region_segment_product_monthly {

  parameter: region_segment_selection {
    group_label: "Self Service"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Business Unit"
    type: string
    allowed_value: {value: "Region"}
    allowed_value: {value: "Sub-Region"}
    allowed_value: {value: "Segment"}
  }

  parameter: product_selection {
    group_label: "Self Service"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Business Unit"
    type: string
    allowed_value: {value: "Business Unit"}
    allowed_value: {value: "Primary Product"}
    allowed_value: {value: "All Products"}
  }

  parameter: metric_1_selection {
    group_label: "Self Service"
    description: "Lets a user pick a primary metric to analyze"
    type: string
    allowed_value: {value: "$ SaaS Revenue"}
    allowed_value: {value: "Active Organizations"}
    allowed_value: {value: "Sales Qualified Opportunities"}
    allowed_value: {value: "$ Sales Qualified Expected MRR"}
    allowed_value: {value: "Closed Won Opportunities"}
    allowed_value: {value: "$ Closed Won Expected MRR"}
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
    allowed_value: {value: "Closed Won Opportunities"}
    allowed_value: {value: "$ Closed Won Expected MRR"}
    allowed_value: {value: "Ramped AE"}
    allowed_value: {value: "Active AE"}
  }


  dimension: region_segment_dimension {
    group_label: "Self Service"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter region_segment_selection %} = 'Region' then  ${region}
        when {% parameter region_segment_selection %} = 'Sub-Region' then ${sub_region}
        when {% parameter region_segment_selection %} = 'Segment' then ${segment}
      end ;;
  }

  dimension: product_dimension {
    group_label: "Self Service"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter product_selection %} = 'Business Unit' then ${business_unit}
        when {% parameter product_selection %} = 'Primary Product' then ${primary_product_code}
        when {% parameter product_selection %} = 'All Products' then 'All Products'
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
        when {% parameter metric_1_selection %} = 'Closed Won Opportunities' then ${opportunities_closed_won}
        when {% parameter metric_1_selection %} = '$ Closed Won Expected MRR' then ${expected_mrr_closed_won}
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
        when {% parameter metric_2_selection %} = 'Closed Won Opportunities' then ${opportunities_closed_won}
        when {% parameter metric_2_selection %} = '$ Closed Won Expected MRR' then ${expected_mrr_closed_won}
        when {% parameter metric_2_selection %} = 'Ramped AE' then ${ae_ramped}
        when {% parameter metric_2_selection %} = 'Active AE' then ${ae_active}
      end ;;
  }

  dimension: has_product {
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered or business_unit._is_selected or business_unit._is_filtered
      or (product_selection._parameter_value != "'All Products'"
        and product_dimension._is_selected) %}
          true
        {% else %}
          false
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

  measure: opportunities_closed_won {
    group_label: "Opportunities"
    label: "Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_closed_won} end ;;
    description: "Number of Closed Won opportunities"
  }

  measure: opportunities_closed {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_closed_non_additive}
      else ${fact_region_segment_monthly.opportunities_closed} end ;;
    description: "Number of Closed opportunities"
  }

  measure: opportunities_new_business_closed {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_closed_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_closed} end ;;
    description: "Number of Closed new business opportunities"
  }

  measure: opportunities_expansion_closed {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_closed_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_closed} end ;;
    description: "Number of Closed new business opportunities"
  }

  measure: opportunities_cross_sell_closed {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_closed_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_closed} end ;;
    description: "Number of Closed new business opportunities"
  }

  measure: opportunities_sales_qualified {
    group_label: "Opportunities"
    label: "# SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sales_qualified} end ;;
    description: "Number of Closed Won opportunities"
  }

  measure: opportunities_cross_sell_closed_won {
    group_label: "Opportunities"
    label: "# xSell Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_closed_won} end ;;
    description: "Number of Closed Won Cross-Sell opportunities"
  }

  measure: opportunities_cross_sell_sales_qualified {
    group_label: "Opportunities"
    label: "# xSell SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_sales_qualified} end ;;
    description: "Number of Sales Qualified Cross-Sell opportunities"
  }

  measure: opportunities_new_business_ae_closed_won {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz Opps Closed Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_ae_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_ae_closed_won} end ;;
    description: "Number of opportunities that have been Closed Won, qualified by our AE horseman"
  }

  measure: opportunities_new_business_ae_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz SQO - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_ae_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our AE horseman lead sources "
  }

  measure: opportunities_new_business_marketing_closed_won {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz Opps Closed Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_marketing_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_marketing_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our marketing horseman"
  }

  measure: opportunities_new_business_marketing_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz SQO - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_marketing_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our marketing horseman lead sources "
  }

  measure: opportunities_new_business_closed_won {
    group_label: "Opportunities"
    label: "# NewBiz Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_closed_won} end ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_sales_qualified {
    group_label: "Opportunities"
    label: "# New Business SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sales_qualified} end ;;
    description: "Number of sales qualified New Business Opportunities"
  }

  measure: opportunities_new_business_partner_closed_won {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz Opps Closed Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_partner_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_partner_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our partner horseman"
  }

  measure: opportunities_new_business_partner_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz SQO - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_partner_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our partner horseman lead sources "
  }

  measure: opportunities_new_business_sdr_closed_won {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz Opps Closed Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sdr_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sdr_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our SDR horseman"
  }

  measure: opportunities_new_business_sdr_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "# NewBiz SQO - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sdr_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_expansion_closed_won {
    group_label: "Opportunities"
    label: "# Expansion Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_closed_won} end ;;
    description: "Number of Expansion opportunities that have been Closed Won. Expansion in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_expansion_sales_qualified {
    group_label: "Opportunities"
    label: "# Expansion SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_expansion_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_expansion_sales_qualified} end ;;
    description: "Number of Expansion opportunities that have been Sales Qualified by our sales team. Expansion in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_new_business_qualified_meeting {
    group_label: "Opportunities"
    label: "# NewBiz Opps Qualified Meeting"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_qualified_meeting_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_qualified_meeting} end ;;
    description: "Number of opportunities where Qualified Meeting Date is set"
  }

  measure: expected_mrr_new_business_qualified_meeting {
    group_label: "Opportunities"
    label: "$ NewBiz eMRR Qualified Meeting"
    type: number
    sql: case when ${has_product} then ${expected_mrr_new_business_qualified_meeting_non_additive}
      else ${fact_region_segment_monthly.expected_mrr_new_business_qualified_meeting} end ;;
    description: "Expected MRR for opportunities with a Qualified Meeting"
    value_format_name: usd_0
  }

  # Ratios

  measure: mqa_to_sra {
    group_label: "Pipeline Ratios"
    label: "Ratio MQA to SRA"
    type: number
    sql: ${accounts_sales_ready} / nullif(${accounts_marketing_qualified}, 0)  ;;
    description: "% Marketing Qualified Accounts that turn into Sales Ready"
    value_format_name: percent_1
  }

  measure: sra_to_swa {
    group_label: "Pipeline Ratios"
    label: "Ratio - SRA to SWA"
    type: number
    sql: ${accounts_sales_working} / nullif(${accounts_sales_ready}, 0)  ;;
    description: "% Sales Ready Accounts that turn into Sales Working"
    value_format_name: percent_1
  }

  measure: swa_to_new_business_sqo {
    group_label: "Pipeline Ratios"
    label: "Ratio - NewBiz SWA to SQO"
    type: number
    sql: ${opportunities_new_business_sales_qualified} / nullif(${accounts_sales_working}, 0)  ;;
    description: "% Sales Ready Accounts that turn into Sales Working"
    value_format_name: percent_1
  }

  # measure: new_business_sqo_to_closed_won {
  #   group_label: "Pipeline Ratios"
  #   label: "Ratio - NewBiz SQO to Closed Won"
  #   type: number
  #   sql: ${opportunities_new_business_closed_won} / nullif(${opportunities_new_business_sales_qualified}, 0)  ;;
  #   description: "% Sales Ready Accounts that turn into Sales Working"
  #   value_format_name: percent_1
  # }

  measure: opportunity_win_rate {
    group_label: "Pipeline Ratios"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${opportunities_closed_won} / nullif(${opportunities_closed}, 0)  ;;
    description: "% of closed opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_new_business_win_rate {
    group_label: "Pipeline Ratios"
    label: "% NewBiz Win Rate"
    type: number
    sql: ${opportunities_new_business_closed_won} / nullif(${opportunities_new_business_closed}, 0)  ;;
    description: "% of closed New Business opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_expansion_win_rate {
    group_label: "Pipeline Ratios"
    label: "% Expansion Win Rate"
    type: number
    sql: ${opportunities_expansion_closed_won} / nullif(${opportunities_expansion_closed}, 0)  ;;
    description: "% of closed Expansion opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_cross_sell_win_rate {
    group_label: "Pipeline Ratios"
    label: "% x-Sell Win Rate"
    type: number
    sql: ${opportunities_cross_sell_closed_won} / nullif(${opportunities_cross_sell_closed}, 0)  ;;
    description: "% of closed Cross Sell opportunities that were won"
    value_format_name: percent_1
  }

  measure: mrr_new_business_cw_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "$ NewBiz eMRR CW per Ramped AE"
    type: number
    sql: ${expected_mrr_new_business_closed_won} / nullif(${ae_ramped}, 0)  ;;
    description: "Expected Closed Won MRR for new business opportunities / # Ramped AE"
    value_format_name: usd_0
  }

  measure: opportunities_new_business_cw_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "# NewBiz Opps CW per Ramped AE"
    type: number
    sql: ${opportunities_new_business_closed_won} / nullif(${ae_ramped}, 0)  ;;
    description: "Opportunities Closed Won for new business opportunities / # Ramped AE"
    value_format_name: decimal_1
  }

  measure: mrr_existing_business_cw_per_ramped_gwc {
    group_label: "Sales Ratios"
    label: "$ ExistingBiz eMRR CW per Ramped GWC"
    type: number
    sql: (${expected_mrr_cross_sell_closed_won} + ${expected_mrr_expansion_closed_won}) / nullif(${ae_ramped}, 0)  ;;
    description: "Expected Closed Won MRR for existing business opportunities / # Ramped GWC"
    value_format_name: usd_0
  }

  measure: opportunities_existing_business_cw_per_ramped_gwc {
    group_label: "Sales Ratios"
    label: "# ExistingBiz Opps CW per Ramped GWC"
    type: number
    sql: (${opportunities_cross_sell_closed_won} + ${opportunities_expansion_closed_won}) / nullif(${ae_ramped}, 0)  ;;
    description: "Opportunities Closed Won for existing business opportunities / # Ramped GWC"
    value_format_name: decimal_1
  }

  measure: active_organizations {
    group_label: "Organizations"
    type: number
    sql: case when ${has_product} then ${active_organizations_non_additive}
      else ${fact_region_segment_monthly.active_organizations} end ;;
    description: "Count of distinct organizations in a given month with either revenue above 0 or contracts active above 0"
  }

  measure: rev_contributing_organizations {
    group_label: "Organizations"
    type: number
    sql: case when ${has_product} then ${rev_contributing_organizations_non_additive}
      else ${fact_region_segment_monthly.rev_contributing_organizations} end ;;
    description: "Count of distinct organizations in a given month with at least one contract contributing revenue"
  }

  measure: opportunity_sales_qualified_ae_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "# New Biz SQO - Outbound AE per Ramped AE"
    type: number
    sql: ${opportunities_new_business_ae_sales_qualified} / nullif(${ae_ramped}, 0)  ;;
    description: "Number of AE SQOs / # Ramped AE"
    value_format_name: decimal_1
  }

  measure: opportunity_sales_qualified_sdr_per_ramped_sdr {
    group_label: "Sales Ratios"
    label: "# New Biz SQO - Outbound SDR per Ramped SDR"
    type: number
    sql: ${opportunities_new_business_sdr_sales_qualified} / nullif(${sdr_ramped}, 0)  ;;
    description: "Number of SDR SQOs / # Ramped SDR"
    value_format_name: decimal_1
  }

  measure: expected_mrr_sales_qualified_ae_per_ramped_ae {
    group_label: "Sales Ratios"
    label: "$ New Biz eMRR SQ - AE per Ramped AE"
    type: number
    sql: ${expected_mrr_new_business_ae_sales_qualified} / nullif(${ae_ramped}, 0)  ;;
    description: "$ Expected MRR for AE SQOs / # Ramped AE"
    value_format_name: usd_0
  }

  measure: expected_mrr_sales_qualified_sdr_per_ramped_sdr {
    group_label: "Sales Ratios"
    label: "$ New Biz eMRR SQ - SDR per Ramped SDR"
    type: number
    sql: ${expected_mrr_new_business_sdr_sales_qualified} / nullif(${sdr_ramped}, 0)  ;;
    description: "$ Expected MRR for SDR SQOs / # Ramped SDR"
    value_format_name: usd_0
  }

  measure: saas_revenue_per_active_contract {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Active Contract"
    type: number
    sql: ${saas_revenue_usd} / nullif(${contracts_active}, 0)  ;;
    description: ""
    value_format_name: usd_0
  }

  measure: saas_revenue_per_revenue_generating_contract {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Rev Generating Contract"
    type: number
    sql: ${saas_revenue_usd} / nullif(${contracts_generating_revenue}, 0)  ;;
    description: ""
    value_format_name: usd_0
  }

  measure: saas_revenue_per_active_organization {
    group_label: "Revenue Ratios"
    label: "SaaS Revenue per Active Organization"
    type: number
    sql: ${saas_revenue_usd} / nullif(${active_organizations}, 0)  ;;
    description: ""
    value_format_name: usd_0
  }

#
#
#



}
