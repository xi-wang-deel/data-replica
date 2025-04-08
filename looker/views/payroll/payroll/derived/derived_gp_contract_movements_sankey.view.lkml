view: derived_gp_contract_movements_sankey {
    derived_table: {
      sql: with payroll_cycles_base as (
              select *
                      , row_number() over (partition by payroll_legal_entity_id order by cycle_start_date) as rn
              from analytics.payroll.fact_payroll_cycles
              where payroll_event_type = 'REGULAR'
              ),

              payroll_cycles_final as (

              select payroll_legal_entity_id
                      , cycle_start_date
                      , payroll_event_id
                      , true as is_first_regular_cycle
              from payroll_cycles_base
              where rn = 1
              ),

              contracts_base as (
              select date_trunc('month', ea.activity_date) as month_from
                      , ea.payroll_legal_entity_id
                      , ea.payroll_organization_id
                      , ea.contract_oid
                      , max(case when ea.is_parallel_payroll = true then 1 else 0 end) as is_parallel_payroll
                      , max(case when at.is_pay_group = true then 1 else 0 end) as is_paygroup_contract
                      , max(case when date_trunc('month', c.termination_end_date) = month_from then 1 else 0 end) as has_termination
                      , max(case when date_trunc('month', c.termination_end_date) < month_from then 1 else 0 end) as is_past_termination_on_payroll
                      , max(case when pc.is_first_regular_cycle = true then 1 else 0 end) as is_new_contract_new_entity
                      , max(case when pp.employee_status = 'starter' and pc.is_first_regular_cycle = false then 1 else 0 end) as is_new_contract_old_entity
              from analytics.payroll.fact_gp_employments_activity ea
                  left join analytics.platform.fact_admin_tags at
                      on at.organization_id = ea.payroll_organization_id
                  left join analytics.payroll.dim_gp_entities gpe
                      on gpe.payroll_legal_entity_id = ea.payroll_legal_entity_id
                  left join analytics.core.dim_contracts c
                      on c.contract_oid = ea.contract_oid
                  left join payroll_cycles_final pc
                      on pc.payroll_event_id = ea.payroll_event_id
                  left join analytics.payroll.fact_payroll_processing pp
                      on pp.contract_oid = ea.contract_oid and pp.payroll_event_id = ea.payroll_event_id
              where gpe.has_embedded_payroll_enabled = false
                  and gpe.is_soft_gp_enabled = false
                  and activity_date >= dateadd('month', -2, date_trunc('month', current_date()))
    and activity_date < date_trunc('month', current_date())
              group by all
              order by 4,1
                  )

              , base_with_status as (

              select *
                      , case when is_paygroup_contract = 1 then 'pyg contract'
                          when is_parallel_payroll = 1 then 'parallel payroll'
                          when is_new_contract_new_entity = 1 then 'new contract with entity onboarding'
                          when is_new_contract_old_entity = 1 then 'new contract with existing entity'
                          when is_past_termination_on_payroll = 1 then 'past termination, still in payroll'
                          when has_termination = 1 then 'termination'
                              else 'active gp base' end as contract_status
              from contracts_base)

              , lead_month_base as (
              select contract_oid
                      , month_from
                      , contract_status as status_from
                      , lead(month_from) over (partition by contract_oid order by month_from) as month_to
                      , lead(status_from) over (partition by contract_oid order by month_from) as status_to

                      , lead(month_from, 2) over (partition by contract_oid order by month_from) as month_to_2
                      , lead(status_from, 2) over (partition by contract_oid order by month_from) as status_to_2

                      , row_number() over (partition by contract_oid order by month_from) as rn
              from base_with_status
              order by 1,2)

              , first_month as (
              select concat(month_from::string, ' - ', coalesce(status_from::string, 'no payroll cycle')) as node_1
                      , concat(coalesce(month_to::string, dateadd('month', 1, month_from)), ' - ', coalesce(status_to::string, 'no payroll cycle')) as node_2
                      , count(distinct contract_oid) as cnt_contracts
              from lead_month_base
              where month_from = dateadd('month', -2, date_trunc('month', current_date())) and rn = 1
              group by all)

              , second_month as (
              select 'future_contracts' as node_1
                      , concat(coalesce(month_from::string, dateadd('month', 0, month_from)), ' - ', coalesce(status_from::string, 'no payroll cycle')) as node_2
                      , count(distinct contract_oid) as cnt_contracts
              from lead_month_base
              where month_from = dateadd('month', -1, date_trunc('month', current_date())) and rn = 1
              group by all)


              select node_1
                    , node_2
                    , cnt_contracts
              from (
              select *
              from first_month
              union all
              select *
              from second_month)
              order by 3 desc ;;
    }


    measure: count {
      type: count
      drill_fields: [detail*]
    }

    dimension: node_1 {
      type: string
      sql: ${TABLE}."NODE_1" ;;
    }

    dimension: node_2 {
      type: string
      sql: ${TABLE}."NODE_2" ;;
    }

    dimension: cnt_contracts {
      type: number
      hidden: yes
      sql: ${TABLE}."CNT_CONTRACTS" ;;
    }

    measure: count_contracts {
      type: sum
      sql:  ${TABLE}."CNT_CONTRACTS" ;;
    }

    set: detail {
      fields: [
        node_1,
        node_2,
        cnt_contracts
      ]
    }
  }
