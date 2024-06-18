include: "/looker/views/dbt_core/base/fact_region_segment_product_monthly.view.lkml"

view: +fact_region_segment_product_monthly {

  parameter: segmentation_selection {
    group_label: "Self Service"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Business Unit"
    type: string
    allowed_value: {value: "Region"}
    allowed_value: {value: "Sub-Region"}
    allowed_value: {value: "Segment"}
    allowed_value: {value: "Business Unit"}
    allowed_value: {value: "Primary Product"}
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


  dimension: segmentation_dimension {
    group_label: "Self Service"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter segmentation_selection %} = 'Region' then  ${region}
        when {% parameter segmentation_selection %} = 'Sub-Region' then ${sub_region}
        when {% parameter segmentation_selection %} = 'Segment' then ${segment}
        when {% parameter segmentation_selection %} = 'Business Unit' then ${business_unit}
        when {% parameter segmentation_selection %} = 'Primary Product' then ${primary_product_code}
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

# Non additive measures

  measure: accounts_marketing_qualified {
    group_label: "Accounts"
    type: number
    sql: case when ${has_product} then ${accounts_marketing_qualified_non_additive}
      else ${fact_region_segment_monthly.accounts_marketing_qualified} end ;;
    description: "Number of Marketing Qualified accounts, who have shown interest in Deel by interacting with our advertising program"
    }

  measure: accounts_sales_ready {
    group_label: "Accounts"
    type: number
    sql: case when ${has_product} then ${accounts_sales_ready_non_additive}
      else ${fact_region_segment_monthly.accounts_sales_ready} end ;;
    description: "Number of accounts deemed ready for our Sales team to start working"
    }

  measure: accounts_sales_working {
    group_label: "Accounts"
    type: number
    sql: case when ${has_product} then ${accounts_sales_working_non_additive}
      else ${fact_region_segment_monthly.accounts_sales_working} end ;;
    description: "Number of accounts our Sales team has begun working on"
    }

  measure: opportunities_closed_won {
    group_label: "Opportunities Closed Won"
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

  measure: opportunities_upsell_closed {
    hidden: yes
    type: number
    sql: case when ${has_product} then ${opportunities_upsell_closed_non_additive}
      else ${fact_region_segment_monthly.opportunities_upsell_closed} end ;;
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
    group_label: "Opportunities Sales Qualified"
    label: "SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sales_qualified} end ;;
    description: "Number of Closed Won opportunities"
  }

  measure: opportunities_cross_sell_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Cross-Sell Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_closed_won} end ;;
    description: "Number of Closed Won Cross-Sell opportunities"
  }

  measure: opportunities_cross_sell_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "Cross-Sell SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_sales_qualified} end ;;
    description: "Number of Sales Qualified Cross-Sell opportunities"
  }

  measure: opportunities_ae_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Opps Closed Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_ae_closed_won_non_additive}
    else ${fact_region_segment_monthly.opportunities_ae_closed_won} end ;;
    description: "Number of opportunities that have been Closed Won, qualified by our AE horseman"
  }

  measure: opportunities_ae_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "SQO - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_ae_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our AE horseman lead sources "
    }

  measure: opportunities_marketing_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Opps Closed Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_marketing_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_marketing_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our marketing horseman"
  }

  measure: opportunities_marketing_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "SQO - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_marketing_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our marketing horseman lead sources "
  }

  measure: opportunities_new_business_closed_won {
    group_label: "Opportunities Closed Won"
    label: "NewBiz Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_closed_won} end ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "New Business SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sales_qualified} end ;;
    description: "Number of sales qualified New Business Opportunities"
  }

  measure: opportunities_partner_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Opps Closed Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_partner_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_partner_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our partner horseman"
  }

  measure: opportunities_partner_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "SQO - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_partner_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our partner horseman lead sources "
  }

  measure: opportunities_new_business_marketing_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "NewBiz SQO - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_marketing_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_existing_business_marketing_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "ExistingBiz SQO - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_marketing_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_new_business_ae_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "NewBiz SQO - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_ae_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "ExistingBiz SQO - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_ae_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "NewBiz SQO - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sdr_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "ExistingBiz SQO - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_sdr_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_new_business_partner_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "NewBiz SQO - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_partner_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "ExistingBiz SQO - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_partner_sales_qualified} end ;;
    description: ""
  }

  measure: opportunities_new_business_marketing_closed_won {
    group_label: "Opportunities Closed Won"
    label: "NewBiz Opps Closed Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_marketing_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_marketing_closed_won} end ;;
    description: ""
  }

  measure: opportunities_existing_business_marketing_closed_won {
    group_label: "Opportunities Closed Won"
    label: "ExistingBiz Opps Closed Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_marketing_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_marketing_closed_won} end ;;
    description: ""
  }

  measure: opportunities_new_business_ae_closed_won {
    group_label: "Opportunities Closed Won"
    label: "NewBiz Opps Closed Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_ae_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_ae_closed_won} end ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_closed_won {
    group_label: "Opportunities Closed Won"
    label: "ExistingBiz Opps Closed Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_ae_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_ae_closed_won} end ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_closed_won {
    group_label: "Opportunities Closed Won"
    label: "NewBiz Opps Closed Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sdr_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sdr_closed_won} end ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_closed_won {
    group_label: "Opportunities Closed Won"
    label: "ExistingBiz Opps Closed Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_sdr_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_sdr_closed_won} end ;;
    description: ""
  }

  measure: opportunities_new_business_partner_closed_won {
    group_label: "Opportunities Closed Won"
    label: "NewBiz Opps Closed Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_partner_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_partner_closed_won} end ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_closed_won {
    group_label: "Opportunities Closed Won"
    label: "ExistingBiz Opps Closed Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_existing_business_partner_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_existing_business_partner_closed_won} end ;;
    description: ""
  }

  measure: opportunities_sdr_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Opps Closed Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_sdr_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_sdr_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our SDR horseman"
  }

  measure: opportunities_sdr_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "SQO - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sdr_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_upsell_closed_won {
    group_label: "Opportunities Closed Won"
    label: "Upsell Opps Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_upsell_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_upsell_closed_won} end ;;
    description: "Number of Upsell opportunities that have been Closed Won. Upsell in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_upsell_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "Upsell SQO"
    type: number
    sql: case when ${has_product} then ${opportunities_upsell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_upsell_sales_qualified} end ;;
    description: "Number of Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }



  # Ratios

  measure: mqa_to_sra {
    group_label: "Ratios"
    label: "% MQA to SRA"
    type: number
    sql: ${accounts_sales_ready} / nullif(${accounts_marketing_qualified}, 0)  ;;
    description: "% Marketing Qualified Accounts that turn into Sales Ready"
    value_format_name: percent_1
  }

  measure: sra_to_swa {
    group_label: "Ratios"
    label: "% SRA to SWA"
    type: number
    sql: ${accounts_sales_working} / nullif(${accounts_sales_ready}, 0)  ;;
    description: "% Sales Ready Accounts that turn into Sales Working"
    value_format_name: percent_1
  }

  measure: swa_to_new_business_sqo {
    group_label: "Ratios"
    label: "% NewBiz SWA to SQO"
    type: number
    sql: ${opportunities_new_business_sales_qualified} / nullif(${accounts_sales_working}, 0)  ;;
    description: "% Sales Ready Accounts that turn into Sales Working"
    value_format_name: percent_1
  }

  measure: new_business_sqo_to_closed_won {
    group_label: "Ratios"
    label: "% NewBiz SQO to Closed Won"
    type: number
    sql: ${opportunities_new_business_closed_won} / nullif(${opportunities_new_business_sales_qualified}, 0)  ;;
    description: "% Sales Ready Accounts that turn into Sales Working"
    value_format_name: percent_1
  }

  measure: opportunity_win_rate {
    group_label: "Ratios"
    label: "% Opportunity Win Rate"
    type: number
    sql: ${opportunities_closed_won} / nullif(${opportunities_closed}, 0)  ;;
    description: "% of closed opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_new_business_win_rate {
    group_label: "Ratios"
    label: "% NewBiz Win Rate"
    type: number
    sql: ${opportunities_new_business_closed_won} / nullif(${opportunities_new_business_closed}, 0)  ;;
    description: "% of closed New Business opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_upsell_win_rate {
    group_label: "Ratios"
    label: "% Upsell Win Rate"
    type: number
    sql: ${opportunities_upsell_closed_won} / nullif(${opportunities_upsell_closed}, 0)  ;;
    description: "% of closed Upsell opportunities that were won"
    value_format_name: percent_1
  }

  measure: opportunity_cross_sell_win_rate {
    group_label: "Ratios"
    label: "% x-Sell Win Rate"
    type: number
    sql: ${opportunities_cross_sell_closed_won} / nullif(${opportunities_cross_sell_closed}, 0)  ;;
    description: "% of closed Cross Sell opportunities that were won"
    value_format_name: percent_1
  }

  measure: paid_marketing_cost_per_newbiz_sqo {
    group_label: "Ratios"
    label: "$ Paid Cost per NewBiz SQO"
    type: number
    sql: ${paid_marketing_cost} / nullif(${opportunities_new_business_marketing_sales_qualified}, 0)  ;;
    description: "% of closed Cross Sell opportunities that were won"
    value_format_name: usd_0
  }

  measure: paid_marketing_cost_per_newbiz_closed_won {
    group_label: "Ratios"
    label: "$ Paid Cost per NewBiz CW"
    type: number
    sql: ${paid_marketing_cost} / nullif(${opportunities_new_business_marketing_closed_won}, 0)  ;;
    description: "% of closed Cross Sell opportunities that were won"
    value_format_name: usd_0
  }


}
