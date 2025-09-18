view: rpt_product_pipeline_stage_analysis {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_stage_analysis
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_stage_analysis
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_FOA' ;;
## Created date:11/11/24;;
## Updated date:09/09/25;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: winrate_within_months {
    type: number
    description: "Parameter used to define timeframe for winrate calculation"
    default_value: "6"
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: primary_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.primary_key ;;
    description: "Surrogate key of Salesforce opportunity ID and Salesforce stage name"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Identifier for an opportunity in Salesforce"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}.opportunity_name ;;
    description: "Name of the opportunity"
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}.opportunity_owner_region ;;
    description: "The sales region the user is supporting"
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}.opportunity_owner_sub_region ;;
    description: "Sales subregion the user is supporting"
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}.opportunity_owner_segment ;;
    description: "Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified 'no_business_unit_attributed' will be used"
  }

  dimension: num_products {
    type: number
    sql: ${TABLE}.num_products ;;
    description: "Number of primary products in total on all the opportunity's line items, excluding DHR"
  }

  dimension: product_code_list {
    type: string
    sql: ${TABLE}.product_code_list ;;
    description: ""
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}.opportunity_type ;;
    description: "One of:
    - New Business
    - Existing Business
    - Expansion CSM
    - Partner Referral
    - Partnership Opportunity
    - Alliance Opportunity
    - Latam Partnership"
  }

  dimension: opportunity_close_date {
    type: date
    sql: ${TABLE}.opportunity_close_date ;;
    description: "The date of when the opportunity was closed (with any outcome)"
  }

  dimension: stage_index {
    type: string
    sql: ${TABLE}.stage_index ;;
    description: "Integer index from stage_name_ordered"
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}.stage_name ;;
    description: "Status of opportunity on salesforce. 'Closed Lost' is excluded.

    | Stage Name               | description                                                    |
    |--------------------------|----------------------------------------------------------------|
    | Closed Won               | Opportunity is closed. Sales process is done. Prospect is won. |
    | Evaluation               | Prospect is evaluating the product.                            |
    | Interest                 | Prospect is interested in Deel product.                        |
    | Proposal \ Negotiation   | Pricing proposal is sent. Working on negotiation.              |
    | Onboarding               | Prospect is on onboarding stage to Deel product.               |
    | Mutual Agreement         | -                                                              |
    | Unqualified              | Prospect is not qualified enough to proceed sales process.     |
    | First Client to Deel     | It is first client to Deel.                                    |"
  }

  dimension: is_reached_stage_date_interpolated {
    type: yesno
    sql: ${TABLE}.is_reached_stage_date_interpolated ;;
    description: "Whether or not reached_stage_date has been calculated from surrounding reached_stage_date"
  }

  dimension: reached_stage_date {
    type: date
    sql: ${TABLE}.reached_stage_date ;;
    description: "Date of the first time a Salesforce opportunity was in a stage. Derived from daily snapshots"
  }

  dimension: days_to_next_stage {
    type: number
    sql: ${TABLE}.days_to_next_stage ;;
    description: "Days it took for opportunity to reach the next stage. NULL if reached_stage_date cannot be interpolated from surrounding reached_stage_date"
  }

  dimension: days_to_onboarding {
    type: number
    sql: ${TABLE}.days_to_onboarding ;;
    description: "Days it took for opportunity to reach onboarding. NULL if reached_stage_date cannot be interpolated from surrounding reached_stage_date"
  }

  dimension: days_to_closed_won {
    type: number
    sql: ${TABLE}.days_to_closed_won ;;
    description: "Days it took for opportunity to reach closed won. NULL if no daily snapshots of opportunity in closed won exists"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: avg_days_to_next_stage {
    type: average
    sql: ${days_to_next_stage} ;;
  }

  measure: avg_days_to_onboarding {
    type: average
    sql: ${days_to_onboarding} ;;
  }

  measure: avg_days_to_closed_won {
    type: average
    sql: ${days_to_closed_won} ;;
  }

  measure: count_won_opportunities {
    type: sum
    sql:
      case
        when ${days_to_closed_won} is not null
          and ${opportunity_close_date} > ${reached_stage_date}
          and ${opportunity_close_date} <= dateadd('month', {% parameter winrate_within_months %}, ${reached_stage_date})
          then 1
        else 0
      end ;;
  }

  measure: count_opportunities {
    type: sum
    sql: case when ${reached_stage_date} is not null then 1 else 0 end ;;
  }

  measure: avg_win_rate {
    type: number
    sql: 1.0 * sum(
        case
          when ${days_to_closed_won} is not null
            and ${opportunity_close_date} > ${reached_stage_date}
            and ${opportunity_close_date} <= dateadd('month', {% parameter winrate_within_months %}, ${reached_stage_date})
            then 1
          else 0
        end
      ) / nullif(sum(case when ${reached_stage_date} is not null then 1 else 0 end), 0) ;;
    value_format_name: percent_2  # or whatever formatting you prefer
  }

#}

}
