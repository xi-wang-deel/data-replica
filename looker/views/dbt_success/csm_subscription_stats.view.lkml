view: csm_subscription_stats {
    derived_table: {
     sql:
        with customer_success_manager as (
          select
              user_id,
              user_name
          from
              analytics.dbt_sales.dim_salesforce_user
          where team ilike '%success%' or department ilike '%success%'
        ),

        cs_stats_by_sub as (
            select
                csm.user_id  as user_id,
                cr.subscription_start as subscription_start,
                coalesce(sum(cr.mrr_start), 0) as start_revenue
            from analytics.dbt_success.churn_and_retention_2mth_org_level cr
                left join analytics.dbt_postgres_rds.dim_organization o
                    on o.organization_id = cr.organization_id
                left join customer_success_manager csm
                    on o.csm_id = csm.user_id
            where datediff(month, cr.subscription_start, cr.analysed_month) = 0
            and (not (o.is_fake_org) or (o.is_fake_org) is null)
            group by 1,2
        )

        select
            csm.user_id  as user_id,
            cr.subscription_start as subscription_start,
            cr.analysed_month as analysed_month,
            coalesce(csbs.start_revenue,0) as start_revenue
        from analytics.dbt_success.churn_and_retention_2mth_org_level cr
            left join analytics.dbt_postgres_rds.dim_organization o
                on o.organization_id = cr.organization_id
            left join customer_success_manager csm
                on o.csm_id = csm.user_id
            left join cs_stats_by_sub csbs
                on csbs.user_id = csm.user_id
                and csbs.subscription_start = cr.subscription_start
        where (not (o.is_fake_org) or (o.is_fake_org) is null);;
    }

  dimension: id {
    hidden: yes
    primary_key: yes
    sql:CONCAT(${TABLE}."SUBSCRIPTION_START", ${TABLE}."ANALYSED_MONTH", ${TABLE}."USER_ID");;
  }

  measure: count {
    hidden: yes
    type: count
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension_group: subscription_start {
    type: time
    hidden: yes
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SUBSCRIPTION_START" ;;
  }

  dimension_group: analysed_month {
    type: time
    hidden: yes
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension: month_since_start {
    hidden: yes
    type: number
    sql: datediff(month, ${subscription_start_date}, ${analysed_month_date});;
  }

  measure: start_revenue_sum {
    group_label: "Leaderboard Measures"
    label: "CSM Sub Start Rev (3-7)"
    type: sum
    value_format_name: currency_value_format
    sql: case when ${month_since_start} >= 3 and ${month_since_start} <= 7 then ${TABLE}."START_REVENUE" end ;;
  }

  set: detail {
    fields: [user_id, subscription_start_month, start_revenue_sum]
  }
}
