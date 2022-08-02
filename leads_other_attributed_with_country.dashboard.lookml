- dashboard: leads__other_attributed_with_country_null_country_for_li__tw_2
  title: Leads - other attributed with Country [null country for LI & TW] 2
  layout: newspaper
  preferred_viewer: dashboards-next
  description: ''
  preferred_slug: U8e1KZlDMKCDUBAbV3DitE
  elements:
  - title: Leads Month over Month by Channel
    name: Leads Month over Month by Channel
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_column
    fields: [multi_channel_overview_country_dashboard.leads, multi_channel_overview_country_dashboard.period_month,
      multi_channel_overview_country_dashboard.channel]
    pivots: [multi_channel_overview_country_dashboard.channel]
    fill_fields: [multi_channel_overview_country_dashboard.period_month]
    filters: {}
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: normal
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: true
    show_silhouette: false
    totals_color: "#808080"
    y_axes: [{label: Number of Leads, orientation: left, series: [{axisId: affiliates
              - multi_channel_ovierview_dashboard.leads, id: affiliates - multi_channel_ovierview_dashboard.leads,
            name: affiliates}, {axisId: bing_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.leads, name: bing_paid_ads},
          {axisId: blog_banners - multi_channel_ovierview_dashboard.leads, id: blog_banners
              - multi_channel_ovierview_dashboard.leads, name: blog_banners}, {axisId: capterra
              - multi_channel_ovierview_dashboard.leads, id: capterra - multi_channel_ovierview_dashboard.leads,
            name: capterra}, {axisId: email - multi_channel_ovierview_dashboard.leads,
            id: email - multi_channel_ovierview_dashboard.leads, name: email}, {axisId: facebook_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: facebook_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: facebook_paid_ads}, {axisId: google_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.leads, name: google_paid_ads},
          {axisId: linkedin_paid_ads - multi_channel_ovierview_dashboard.leads, id: linkedin_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: linkedin_paid_ads},
          {axisId: long_tail - multi_channel_ovierview_dashboard.leads, id: long_tail
              - multi_channel_ovierview_dashboard.leads, name: long_tail}, {axisId: organic_content
              - multi_channel_ovierview_dashboard.leads, id: organic_content - multi_channel_ovierview_dashboard.leads,
            name: organic_content}, {axisId: organic_core - multi_channel_ovierview_dashboard.leads,
            id: organic_core - multi_channel_ovierview_dashboard.leads, name: organic_core},
          {axisId: organic_social - multi_channel_ovierview_dashboard.leads, id: organic_social
              - multi_channel_ovierview_dashboard.leads, name: organic_social}, {
            axisId: organic_twitter - multi_channel_ovierview_dashboard.leads, id: organic_twitter
              - multi_channel_ovierview_dashboard.leads, name: organic_twitter}, {
            axisId: other_paid_ads - multi_channel_ovierview_dashboard.leads, id: other_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: other_paid_ads}, {
            axisId: partnerships - multi_channel_ovierview_dashboard.leads, id: partnerships
              - multi_channel_ovierview_dashboard.leads, name: partnerships}, {axisId: quora_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: quora_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: quora_paid_ads}, {axisId: reddit_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.leads, name: reddit_paid_ads},
          {axisId: trustpilot - multi_channel_ovierview_dashboard.leads, id: trustpilot
              - multi_channel_ovierview_dashboard.leads, name: trustpilot}, {axisId: twitter_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: twitter_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: '0'
    series_types: {}
    show_dropoff: false
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 2
    col: 0
    width: 12
    height: 11
  - title: Leads Month over Month by Channel Stacked
    name: Leads Month over Month by Channel Stacked
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_column
    fields: [multi_channel_overview_country_dashboard.leads, multi_channel_overview_country_dashboard.period_month,
      multi_channel_overview_country_dashboard.channel]
    pivots: [multi_channel_overview_country_dashboard.channel]
    fill_fields: [multi_channel_overview_country_dashboard.period_month]
    filters: {}
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: percent
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    y_axes: [{label: Share of Channel, orientation: left, series: [{axisId: affiliates
              - multi_channel_ovierview_dashboard.leads, id: affiliates - multi_channel_ovierview_dashboard.leads,
            name: affiliates}, {axisId: bing_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.leads, name: bing_paid_ads},
          {axisId: blog_banners - multi_channel_ovierview_dashboard.leads, id: blog_banners
              - multi_channel_ovierview_dashboard.leads, name: blog_banners}, {axisId: capterra
              - multi_channel_ovierview_dashboard.leads, id: capterra - multi_channel_ovierview_dashboard.leads,
            name: capterra}, {axisId: email - multi_channel_ovierview_dashboard.leads,
            id: email - multi_channel_ovierview_dashboard.leads, name: email}, {axisId: facebook_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: facebook_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: facebook_paid_ads}, {axisId: google_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.leads, name: google_paid_ads},
          {axisId: linkedin_paid_ads - multi_channel_ovierview_dashboard.leads, id: linkedin_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: linkedin_paid_ads},
          {axisId: long_tail - multi_channel_ovierview_dashboard.leads, id: long_tail
              - multi_channel_ovierview_dashboard.leads, name: long_tail}, {axisId: organic_content
              - multi_channel_ovierview_dashboard.leads, id: organic_content - multi_channel_ovierview_dashboard.leads,
            name: organic_content}, {axisId: organic_core - multi_channel_ovierview_dashboard.leads,
            id: organic_core - multi_channel_ovierview_dashboard.leads, name: organic_core},
          {axisId: organic_social - multi_channel_ovierview_dashboard.leads, id: organic_social
              - multi_channel_ovierview_dashboard.leads, name: organic_social}, {
            axisId: organic_twitter - multi_channel_ovierview_dashboard.leads, id: organic_twitter
              - multi_channel_ovierview_dashboard.leads, name: organic_twitter}, {
            axisId: other_paid_ads - multi_channel_ovierview_dashboard.leads, id: other_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: other_paid_ads}, {
            axisId: partnerships - multi_channel_ovierview_dashboard.leads, id: partnerships
              - multi_channel_ovierview_dashboard.leads, name: partnerships}, {axisId: quora_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: quora_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: quora_paid_ads}, {axisId: reddit_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.leads, name: reddit_paid_ads},
          {axisId: trustpilot - multi_channel_ovierview_dashboard.leads, id: trustpilot
              - multi_channel_ovierview_dashboard.leads, name: trustpilot}, {axisId: twitter_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: twitter_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: ''
    series_types: {}
    show_dropoff: false
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 2
    col: 12
    width: 12
    height: 11
  - title: Ratio Unique to Lead Month over Month by Channel
    name: Ratio Unique to Lead Month over Month by Channel
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_line
    fields: [multi_channel_overview_country_dashboard.period_month, multi_channel_overview_country_dashboard.channel,
      multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads]
    pivots: [multi_channel_overview_country_dashboard.channel]
    filters:
      multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads: "<1"
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    color_application:
      collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      palette_id: 5d189dfc-4f46-46f3-822b-bfb0b61777b1
      options:
        steps: 5
    y_axes: [{label: Ratio Unique to Lead, orientation: left, series: [{axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: affiliates - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: affiliates}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: bing_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: blog_banners - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: blog_banners}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: capterra - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: capterra}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: email - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: email}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: facebook_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: facebook_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: google_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: linkedin_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: linkedin_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: long_tail - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: long_tail}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: organic_content - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_content}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: organic_core - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_core}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: organic_social - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_social}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: organic_twitter - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_twitter}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: other_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: other_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: partnerships - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: partnerships}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: quora_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: quora_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: reddit_paid_ads}, {axisId: multi_channel_overview_country_dashboard.Ratio_Uniques_to_Leads,
            id: twitter_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: ''
    series_types: {}
    series_colors: {}
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    ordering: none
    show_null_labels: false
    show_dropoff: true
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 13
    col: 0
    width: 12
    height: 10
  - name: ''
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: "## <center>Leads</center>"
    row: 0
    col: 0
    width: 24
    height: 2
  - name: " (2)"
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: "## <center>Sales Qualified Opportunities</center>"
    row: 23
    col: 0
    width: 24
    height: 2
  - title: SQOs Month over Month by Channel
    name: SQOs Month over Month by Channel
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_column
    fields: [multi_channel_overview_country_dashboard.period_month, multi_channel_overview_country_dashboard.channel,
      multi_channel_overview_country_dashboard.SQOs]
    pivots: [multi_channel_overview_country_dashboard.channel]
    fill_fields: [multi_channel_overview_country_dashboard.period_month]
    filters: {}
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: normal
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: true
    show_silhouette: false
    totals_color: "#808080"
    y_axes: [{label: Number of Leads, orientation: left, series: [{axisId: affiliates
              - multi_channel_ovierview_dashboard.leads, id: affiliates - multi_channel_ovierview_dashboard.leads,
            name: affiliates}, {axisId: bing_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.leads, name: bing_paid_ads},
          {axisId: blog_banners - multi_channel_ovierview_dashboard.leads, id: blog_banners
              - multi_channel_ovierview_dashboard.leads, name: blog_banners}, {axisId: capterra
              - multi_channel_ovierview_dashboard.leads, id: capterra - multi_channel_ovierview_dashboard.leads,
            name: capterra}, {axisId: email - multi_channel_ovierview_dashboard.leads,
            id: email - multi_channel_ovierview_dashboard.leads, name: email}, {axisId: facebook_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: facebook_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: facebook_paid_ads}, {axisId: google_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.leads, name: google_paid_ads},
          {axisId: linkedin_paid_ads - multi_channel_ovierview_dashboard.leads, id: linkedin_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: linkedin_paid_ads},
          {axisId: long_tail - multi_channel_ovierview_dashboard.leads, id: long_tail
              - multi_channel_ovierview_dashboard.leads, name: long_tail}, {axisId: organic_content
              - multi_channel_ovierview_dashboard.leads, id: organic_content - multi_channel_ovierview_dashboard.leads,
            name: organic_content}, {axisId: organic_core - multi_channel_ovierview_dashboard.leads,
            id: organic_core - multi_channel_ovierview_dashboard.leads, name: organic_core},
          {axisId: organic_social - multi_channel_ovierview_dashboard.leads, id: organic_social
              - multi_channel_ovierview_dashboard.leads, name: organic_social}, {
            axisId: organic_twitter - multi_channel_ovierview_dashboard.leads, id: organic_twitter
              - multi_channel_ovierview_dashboard.leads, name: organic_twitter}, {
            axisId: other_paid_ads - multi_channel_ovierview_dashboard.leads, id: other_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: other_paid_ads}, {
            axisId: partnerships - multi_channel_ovierview_dashboard.leads, id: partnerships
              - multi_channel_ovierview_dashboard.leads, name: partnerships}, {axisId: quora_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: quora_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: quora_paid_ads}, {axisId: reddit_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.leads, name: reddit_paid_ads},
          {axisId: trustpilot - multi_channel_ovierview_dashboard.leads, id: trustpilot
              - multi_channel_ovierview_dashboard.leads, name: trustpilot}, {axisId: twitter_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: twitter_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: '0'
    series_types: {}
    show_dropoff: false
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 25
    col: 0
    width: 12
    height: 10
  - title: SQOs Month over Month by Channel Stacked
    name: SQOs Month over Month by Channel Stacked
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_column
    fields: [multi_channel_overview_country_dashboard.period_month, multi_channel_overview_country_dashboard.channel,
      multi_channel_overview_country_dashboard.SQOs]
    pivots: [multi_channel_overview_country_dashboard.channel]
    fill_fields: [multi_channel_overview_country_dashboard.period_month]
    filters: {}
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: percent
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    y_axes: [{label: Share of Channel, orientation: left, series: [{axisId: affiliates
              - multi_channel_ovierview_dashboard.leads, id: affiliates - multi_channel_ovierview_dashboard.leads,
            name: affiliates}, {axisId: bing_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.leads, name: bing_paid_ads},
          {axisId: blog_banners - multi_channel_ovierview_dashboard.leads, id: blog_banners
              - multi_channel_ovierview_dashboard.leads, name: blog_banners}, {axisId: capterra
              - multi_channel_ovierview_dashboard.leads, id: capterra - multi_channel_ovierview_dashboard.leads,
            name: capterra}, {axisId: email - multi_channel_ovierview_dashboard.leads,
            id: email - multi_channel_ovierview_dashboard.leads, name: email}, {axisId: facebook_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: facebook_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: facebook_paid_ads}, {axisId: google_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.leads, name: google_paid_ads},
          {axisId: linkedin_paid_ads - multi_channel_ovierview_dashboard.leads, id: linkedin_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: linkedin_paid_ads},
          {axisId: long_tail - multi_channel_ovierview_dashboard.leads, id: long_tail
              - multi_channel_ovierview_dashboard.leads, name: long_tail}, {axisId: organic_content
              - multi_channel_ovierview_dashboard.leads, id: organic_content - multi_channel_ovierview_dashboard.leads,
            name: organic_content}, {axisId: organic_core - multi_channel_ovierview_dashboard.leads,
            id: organic_core - multi_channel_ovierview_dashboard.leads, name: organic_core},
          {axisId: organic_social - multi_channel_ovierview_dashboard.leads, id: organic_social
              - multi_channel_ovierview_dashboard.leads, name: organic_social}, {
            axisId: organic_twitter - multi_channel_ovierview_dashboard.leads, id: organic_twitter
              - multi_channel_ovierview_dashboard.leads, name: organic_twitter}, {
            axisId: other_paid_ads - multi_channel_ovierview_dashboard.leads, id: other_paid_ads
              - multi_channel_ovierview_dashboard.leads, name: other_paid_ads}, {
            axisId: partnerships - multi_channel_ovierview_dashboard.leads, id: partnerships
              - multi_channel_ovierview_dashboard.leads, name: partnerships}, {axisId: quora_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: quora_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: quora_paid_ads}, {axisId: reddit_paid_ads - multi_channel_ovierview_dashboard.leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.leads, name: reddit_paid_ads},
          {axisId: trustpilot - multi_channel_ovierview_dashboard.leads, id: trustpilot
              - multi_channel_ovierview_dashboard.leads, name: trustpilot}, {axisId: twitter_paid_ads
              - multi_channel_ovierview_dashboard.leads, id: twitter_paid_ads - multi_channel_ovierview_dashboard.leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: ''
    series_types: {}
    show_dropoff: false
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 25
    col: 12
    width: 12
    height: 10
  - title: Ratio Lead to SQO Month over Month by Channel
    name: Ratio Lead to SQO Month over Month by Channel
    model: growth
    explore: multi_channel_overview_country_dashboard
    type: looker_line
    fields: [multi_channel_overview_country_dashboard.period_month, multi_channel_overview_country_dashboard.channel,
      multi_channel_overview_country_dashboard.Ratio_Leads_to_SQO]
    pivots: [multi_channel_overview_country_dashboard.channel]
    filters: {}
    sorts: [multi_channel_overview_country_dashboard.period_month desc, multi_channel_overview_country_dashboard.channel]
    limit: 500
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    color_application:
      collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      palette_id: 5d189dfc-4f46-46f3-822b-bfb0b61777b1
      options:
        steps: 5
    y_axes: [{label: Ratio Unique to Lead, orientation: left, series: [{axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: affiliates - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: affiliates}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: bing_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: bing_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: blog_banners - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: blog_banners}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: capterra - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: capterra}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: email - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: email}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: facebook_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: facebook_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: google_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: google_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: linkedin_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: linkedin_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: long_tail - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: long_tail}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: organic_content - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_content}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: organic_core - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_core}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: organic_social - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_social}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: organic_twitter - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: organic_twitter}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: other_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: other_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: partnerships - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: partnerships}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: quora_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: quora_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: reddit_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: reddit_paid_ads}, {axisId: multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            id: twitter_paid_ads - multi_channel_ovierview_dashboard.Ratio_Uniques_to_Leads,
            name: twitter_paid_ads}], showLabels: true, showValues: true, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    hide_legend: false
    label_value_format: ''
    series_types: {}
    series_colors: {}
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    ordering: none
    show_null_labels: false
    show_dropoff: true
    defaults_version: 1
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_fields: []
    listen:
      Channel: multi_channel_overview_country_dashboard.channel
      Period Date: multi_channel_overview_country_dashboard.period_date
    row: 13
    col: 12
    width: 12
    height: 10
  filters:
  - name: Period Date
    title: Period Date
    type: field_filter
    default_value: this year to second
    allow_multiple_values: true
    required: false
    ui_config:
      type: relative_timeframes
      display: inline
      options: []
    model: growth
    explore: multi_channel_overview_country_dashboard
    listens_to_filters: []
    field: multi_channel_overview_country_dashboard.period_date
  - name: Channel
    title: Channel
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
      options: []
    model: growth
    explore: multi_channel_overview_country_dashboard
    listens_to_filters: []
    field: multi_channel_overview_country_dashboard.channel
