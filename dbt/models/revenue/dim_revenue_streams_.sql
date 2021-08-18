{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue",
    "tags": ["revenue_dimensions"]
  })
}}

select 'saasFees' as revenue_stream, 'Contractors SaaS fee' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'serviceFees' as revenue_stream, 'Contractors SaaS fee' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'advanceFee' as revenue_stream, 'Advance fee' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'earlyPayout' as revenue_stream, 'Early payout' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'fxPayinSpread' as revenue_stream, 'Fx spread' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'fxPayoutSpread' as revenue_stream, 'Fx spread' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'fxAdvanceFee' as revenue_stream, 'Fx spread' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'fxDeelCards' as revenue_stream, 'Fx spread' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
union all
select 'fxDeelCardsSpend' as revenue_stream, 'Fx spread' as revenue_category, true as active, '2000-01-01' as valid_from, '2999-12-31' valid_to
