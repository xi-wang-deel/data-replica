view: derived_gp_contract_movements_sankey {
    derived_table: {
      sql: with contracts_preparation as (
select distinct date_trunc('month', activity_date) as activity_month
        , contract_oid
        , monthly_contract_status
from analytics.payroll.fact_gp_employments_activity ea
    left join analytics.payroll.dim_gp_entities gpe
        on gpe.payroll_legal_entity_id = ea.payroll_legal_entity_id
where 1=1
    and (gpe.has_embedded_payroll_enabled = false or gpe.has_embedded_payroll_enabled is null)
    and (gpe.is_soft_gp_enabled = false or gpe.is_soft_gp_enabled is null)
    and date_trunc('month', activity_date) >= dateadd('month', -2, date_trunc('month', current_date))
    and date_trunc('month', activity_date) < date_trunc('month', current_date)
)

, contract_preparation_p2 as (
select *
        , lead(monthly_contract_status) over (partition by contract_oid order by activity_month) as lead_contract_status
from contracts_preparation
)

, contracts_base as (
select distinct contract_oid
from contract_preparation_p2)

, final as (
select cb.contract_oid
        , coalesce(p_p1.activity_month, dateadd('month', -2, date_trunc('month', current_date)))  as month_from
        , coalesce(p_p1.monthly_contract_status, 'feature_contracts') as status_from
        , coalesce(p_p2.activity_month, dateadd('month', -1, date_trunc('month', current_date)))   as month_to
        , coalesce(p_p2.monthly_contract_status, 'past_contracts') as status_to
from contracts_base cb
    left join (select * from contract_preparation_p2 where activity_month = dateadd('month', -2, date_trunc('month', current_date))) p_p1
        on p_p1.contract_oid = cb.contract_oid
    left join (select * from contract_preparation_p2 where activity_month = dateadd('month', -1, date_trunc('month', current_date))) p_p2
        on p_p2.contract_oid = cb.contract_oid)


select concat(month_from, '_', status_from) as node_1
        , concat(month_to, '_', status_to) as node_2
        , count(distinct contract_oid) as cnt_contracts
from final
group by all
order by 3 desc



 ;;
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
