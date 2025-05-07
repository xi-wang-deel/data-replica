delete from transformation.stg_salesforce_deel.stg_salesforce_deel__opportunity_line_items_daily
where id in
(
    select id
    from transformation.stg_salesforce_deel.stg_salesforce_deel__opportunity_line_items_daily
    where id is not null
    qualify (row_number() over (partition by id order by partition_date desc) = 1)
)