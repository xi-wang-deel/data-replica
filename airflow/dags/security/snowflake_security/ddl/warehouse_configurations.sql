{% from 'vars.jinja' import warehouse_, warehouse_configuration_view with context %}
{% from 'wh_config.jinja' import warehouse_configs with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set warehouse_configuration_view = warehouse_configuration_view | default("placeholder") %}

use role monitoring;
use warehouse {{ warehouse_ }};


create or replace view {{ warehouse_configuration_view }} as
select
    column1 as name,
    column2 as size,
    column3 as type,
    column4 as min_cluster_count,
    column5 as max_cluster_count,
    column6 as auto_suspend,
    column7 as enable_query_acceleration,
    column8 as query_acceleration_max_scale_factor
from values
{% for name, warehouse_config in warehouse_configs.items() -%}
  ('{{ name }}', '{{ warehouse_config.size }}', '{{ warehouse_config.type }}', '{{ warehouse_config.min_clusters }}', '{{ warehouse_config.max_clusters }}', '{{ warehouse_config.auto_suspend }}', '{{ warehouse_config.enable_query_acceleration }}', '{{ warehouse_config.query_acceleration_max_scale_factor }}'){{ "," if not loop.last else "" }}
{% endfor %}
;
