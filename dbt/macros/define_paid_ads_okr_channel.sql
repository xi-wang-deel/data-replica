{% macro define_paid_ads_okr_channel() %}
     case
        when funnel_stage in ('conversion', 'consideration') then (
            case
                when marketing_program in ('paid_search', 'paid_brand_search') and utm_source not in ('google', 'bing') then funnel_stage || ' - ' || 'test paid-search'
                when marketing_program = 'paid_social' then funnel_stage || ' - ' || 'test paid-social'
                when marketing_program = 'paid_other' and utm_source in ('google', 'youtube') then funnel_stage || ' - ' || 'google/yt' end
        )
        when funnel_stage not in ('conversion', 'consideration') and utm_source = 'quora' then funnel_stage || ' - ' || 'test paid-social'
        when funnel_stage = 'consideration' and marketing_program = 'paid_other' and utm_source = 'bing' then funnel_stage || ' - ' || 'test paid-social'
        when funnel_stage in ('awareness', 'consideration') and utm_source = 'demandbase' then funnel_stage || ' - ' || 'test display'
        when funnel_stage = 'awareness' and utm_source in ('google','youtube') then funnel_stage || ' - ' || 'google/yt'
        else funnel_stage || ' - ' || utm_source end
{% endmacro %}