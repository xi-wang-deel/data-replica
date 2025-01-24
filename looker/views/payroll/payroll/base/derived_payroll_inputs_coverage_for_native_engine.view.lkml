view: derived_payroll_inputs_coverage_for_native_engine {
  #data_owner: Aleksandra Plentsova
  #product_owner: Nicolas Blasa
  #business_description: replicating the model used here: https://docs.google.com/spreadsheets/d/1JmuKHEITZENlmBFqAaies77eAvYljeqbdchOcyjKaOQ/edit?gid=1618153129#gid=1618153129

  derived_table: {
    sql:with data_input as (
      select payroll_legal_entity_country_code as country_code
              , IFF(has_client_payroll_report, 'Client Payroll Report', '') as has_client_payroll_report
              , IFF(has_pre_submission_documents, 'Pre Submission Documents', '') as has_pre_submission_documents
              , IFF(has_recurring_payroll_items_report, 'Recurring Payroll Items Report', '') as has_recurring_payroll_items_report
              , IFF(has_expenses, 'Expenses Report', '') as has_expenses
              , IFF(has_starter_contracts, 'Onboarding Contracts', '') as has_starter_contracts
              , IFF(has_leaver_contracts, 'Termination Contracts', '') as has_leaver_contracts
              , IFF(has_contracts_data_changes, 'Contracts Data Change', '') as has_contracts_data_changes
              , IFF(has_pension_report, 'Pension Report', '') as has_pension_report
              , IFF(has_time_off_report, 'Time Off Report', '') as has_time_off_report
              , IFF(has_timesheet_report, 'Time Sheet Report', '') as has_timesheet_report
              , count(distinct payroll_legal_entity_id) as cnt_entities
      from analytics.payroll.fact_payroll_cycles
      where 1=1
          and date_trunc('month', cycle_start_date) >= date_trunc('month', current_date()) - 95
          and cycle_state = 'CLOSED'
      group by all)

      , distinct_countries as (
      select distinct country_code
      from data_input)

      , payroll_inputs as (
      SELECT VALUE AS payroll_input_name
      FROM TABLE(FLATTEN(input =>
      ARRAY_CONSTRUCT(
      'Client Payroll Report',
      'Recurring Payroll Items Report',
      'Contracts Data Change',
      'Onboarding Contracts',
      'Time Off Report',
      'Termination Contracts',
      'Time Sheet Report',
      'Pension Report',
      'Expenses Report',
      'Pre Submission Documents'
      )
      ))
      )

      , table_base as(

      select country_code
      , payroll_input_name
      , case when payroll_input_name = 'Client Payroll Report' then 1
      when payroll_input_name = 'Recurring Payroll Items Report' then 2
      when payroll_input_name = 'Contracts Data Change' then 3
      when payroll_input_name = 'Onboarding Contracts' then 4
      when payroll_input_name = 'Time Off Report' then 5
      when payroll_input_name = 'Termination Contracts' then 6
      when payroll_input_name = 'Time Sheet Report' then 7
      when payroll_input_name = 'Pension Report' then 8
      when payroll_input_name = 'Expenses Report' then 9
      when payroll_input_name = 'Pre Submission Documents' then 10 else 11 end as order_number
      from distinct_countries left join payroll_inputs
      )

      , last_valuable_integration as (
      select *
      , array_except(array_construct(has_client_payroll_report::string,
      has_recurring_payroll_items_report::string,
      has_contracts_data_changes::string,
      has_starter_contracts::string,
      has_time_off_report::string,
      has_leaver_contracts::string,
      has_timesheet_report::string,
      has_pension_report::string,
      has_expenses::string,
      has_pre_submission_documents::string), ['', '','','','','','','','', '']) as concat_integrations
      , concat_integrations[array_size(concat_integrations)-1] as last_valuable_integration
      from data_input
      order by 1)

      , final as (
      select country_code
      , last_valuable_integration
      , sum(cnt_entities) as count_entities
      from last_valuable_integration
      group by all)


      select table_base.country_code
      , table_base.order_number
      , payroll_input_name
      , last_valuable_integration
      , count_entities
      , sum(count_entities) over (partition by table_base.country_code) as count_total_entities
      , sum(count_entities) over (partition by table_base.country_code order by order_number rows between unbounded preceding and current row) as count_entities_cumulative
      , count_entities_cumulative / count_total_entities as percent_coverage_cumulative
      from table_base left join final on final.country_code = table_base.country_code
      and final.last_valuable_integration = table_base.payroll_input_name
      order by 1, 2 ;;
  }


  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
  }

  dimension: order_number {
    type: number
    sql: ${TABLE}.order_number ;;
  }

  dimension: payroll_input_name {
    type: string
    sql: ${TABLE}.payroll_input_name ;;
  }

  dimension: last_valuable_integration {
    type: string
    hidden: yes
    sql: ${TABLE}.last_valuable_integration ;;
  }

  dimension: count_entities {
    type: number
    sql: ${TABLE}.count_entities ;;
  }

  dimension: count_total_entities {
    type: number
    sql: ${TABLE}.count_total_entities ;;
  }

  dimension: count_entities_cumulative {
    type: number
    sql: ${TABLE}.count_entities_cumulative ;;
  }

  dimension: percent_coverage_cumulative {
    type: number
    value_format: "0.00%"
    sql: ${TABLE}.percent_coverage_cumulative ;;
  }


}
