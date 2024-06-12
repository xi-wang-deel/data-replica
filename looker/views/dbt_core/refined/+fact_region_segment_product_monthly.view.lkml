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
    allowed_value: {value: "$ Sales Qualified MRR"}
    allowed_value: {value: "Closed Won Opportunities"}
    allowed_value: {value: "$ Closed Won MRR"}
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
    allowed_value: {value: "$ Sales Qualified MRR"}
    allowed_value: {value: "Closed Won Opportunities"}
    allowed_value: {value: "$ Closed Won MRR"}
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
        when {% parameter metric_1_selection %} = '$ Sales Qualified MRR' then ${mrr_sales_qualified}
        when {% parameter metric_1_selection %} = 'Closed Won Opportunities' then ${opportunities_closed_won}
        when {% parameter metric_1_selection %} = '$ Closed Won MRR' then ${mrr_closed_won}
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
        when {% parameter metric_2_selection %} = '$ Sales Qualified MRR' then ${mrr_sales_qualified}
        when {% parameter metric_2_selection %} = 'Closed Won Opportunities' then ${opportunities_closed_won}
        when {% parameter metric_2_selection %} = '$ Closed Won MRR' then ${mrr_closed_won}
        when {% parameter metric_2_selection %} = 'Ramped AE' then ${ae_ramped}
        when {% parameter metric_2_selection %} = 'Active AE' then ${ae_active}
      end ;;
  }

  measure: opportunities_closed_won {
    group_label: "Opportunities Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_closed_won} end ;;
    description: "Number of Closed Won opportunities"
  }

  measure: opportunities_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    type: number
    sql: case when ${has_product} then ${opportunities_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sales_qualified} end ;;
    description: "Number of Closed Won opportunities"
  }

  measure: opportunities_cross_sell_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Cross-Sell Opportunities Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_closed_won} end ;;
    description: "Number of Closed Won Cross-Sell opportunities"
  }

  measure: opportunities_cross_sell_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Cross-Sell Opportunities Sales Qualified"
    type: number
    sql: case when ${has_product} then ${opportunities_cross_sell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_cross_sell_sales_qualified} end ;;
    description: "Number of Sales Qualified Cross-Sell opportunities"
  }

  measure: opportunities_ae_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Opportunities Closed Won - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_ae_closed_won_non_additive}
    else ${fact_region_segment_monthly.opportunities_ae_closed_won} end ;;
    description: "Number of opportunities that have been Closed Won, qualified by our AE horseman"
  }

  measure: opportunities_ae_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Opportunities Sales Qualified - AE"
    type: number
    sql: case when ${has_product} then ${opportunities_ae_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_ae_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our AE horseman lead sources "
    }

  measure: opportunities_marketing_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Opportunities Closed Won - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_marketing_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_marketing_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our marketing horseman"
  }

  measure: opportunities_marketing_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Opportunities Sales Qualified - Marketing"
    type: number
    sql: case when ${has_product} then ${opportunities_marketing_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_marketing_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our marketing horseman lead sources "
  }

  measure: opportunities_new_business_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# New Business Opportunities Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_closed_won} end ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# New Business Opportunities Sales Qualified"
    type: number
    sql: case when ${has_product} then ${opportunities_new_business_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_new_business_sales_qualified} end ;;
    description: "Number of sales qualified New Business Opportunities"
  }

  measure: opportunities_partner_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Opportunities Closed Won - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_partner_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_partner_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our partner horseman"
  }

  measure: opportunities_partner_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Opportunities Sales Qualified - Partner"
    type: number
    sql: case when ${has_product} then ${opportunities_partner_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_partner_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our partner horseman lead sources "
  }

  measure: opportunities_sdr_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Opportunities Closed Won - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_sdr_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_sdr_closed_won} end ;;
    description: "Number of Closed Won opportunities that have been sourced by our SDR horseman"
  }

  measure: opportunities_sdr_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Opportunities Sales Qualified - SDR"
    type: number
    sql: case when ${has_product} then ${opportunities_sdr_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_sdr_sales_qualified} end ;;
    description: "Number of opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_upsell_closed_won {
    group_label: "Opportunities Closed Won"
    label: "# Upsell Opportunities Closed Won"
    type: number
    sql: case when ${has_product} then ${opportunities_upsell_closed_won_non_additive}
      else ${fact_region_segment_monthly.opportunities_upsell_closed_won} end ;;
    description: "Number of Upsell opportunities that have been Closed Won. Upsell in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_upsell_sales_qualified {
    group_label: "Opportunities Sales Qualified"
    label: "# Upsell Opportunities Sales Qualified"
    type: number
    sql: case when ${has_product} then ${opportunities_upsell_sales_qualified_non_additive}
      else ${fact_region_segment_monthly.opportunities_upsell_sales_qualified} end ;;
    description: "Number of Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }

}
