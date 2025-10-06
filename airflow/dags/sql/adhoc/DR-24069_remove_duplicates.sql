delete from transformation.stg_salesforce_deel.stg_salesforce_deel__opportunity_line_items_daily
where partition_date = current_date - 1
and id in (
    select
        distinct id
        from (
            select
                id
                ,count(*) as n_records
            from transformation.stg_salesforce_deel.stg_salesforce_deel__opportunity_line_items_daily
            where partition_date = current_date - 1
            and id is not null
            group by id
            having count(*) > 1
    )
  )
  qualify (row_number() over (partition by id order by partition_date desc)) > 1