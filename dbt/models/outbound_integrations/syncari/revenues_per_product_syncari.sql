{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "syncari",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    round(sum(fr.revenue_in_usd)) as total_revenue_in_usd,
    round(sum(iff(to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as total_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Contractor fees', fr.revenue_in_usd, 0))) as contractor_fees_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Contractor fees' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as contractor_fees_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'EOR', fr.revenue_in_usd, 0))) as eor_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'EOR' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as eor_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Deel shield', fr.revenue_in_usd, 0))) as shield_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Deel shield' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as shield_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Fintech invoice', fr.revenue_in_usd, 0))) as fintech_invoice_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Fintech invoice' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as fintech_invoice_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Fintech withdrawal', fr.revenue_in_usd, 0))) as fintech_withdrawal_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Fintech withdrawal' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as fintech_withdrawal_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'EOR immigration fees', fr.revenue_in_usd, 0))) as eor_immigration_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'EOR immigration fees' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as eor_immigration_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Fintech advance', fr.revenue_in_usd, 0))) as fintech_advance_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Fintech advance' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as fintech_advance_revenue_mtd_in_usd,

    round(sum(iff(rs.revenue_category = 'Premium', fr.revenue_in_usd, 0))) as premium_revenue_in_usd,
    round(sum(iff(rs.revenue_category = 'Premium' and to_char(fr.revenue_date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM'), fr.revenue_in_usd, 0))) as premium_revenue_mtd_in_usd

from {{ ref('fact_revenues') }} fr
    join {{ ref('dim_revenue_stream') }} rs
        on rs.revenue_stream_id = fr.revenue_stream_id
where fr.revenue_date >= date_trunc(year, current_timestamp())
order by 1
