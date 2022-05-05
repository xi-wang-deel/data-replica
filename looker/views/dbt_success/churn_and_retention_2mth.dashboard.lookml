- dashboard: success__churn__retention_2_mth
  title: Success - churn & retention (2 MTH)
  layout: newspaper
  preferred_viewer: dashboards-next
  description: ''
  elements:
  - name: ''
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: |
      #Definitions
      <b>Logo retention</b> = Retained orgs / orgs at the start of the period <br>
      <b>Logo churn</b> = Churned orgs / orgs at the start of the period <br>
      <b>MRR retention</b> = Retained MRR / MRR at the start of the period <br>
      <b>MRR churn</b> = Churned MRR / MRR at the start of the period <br>
      <b>Net revenue retention</b> = (MRR + upsell - downsell - churn) / MRR <br>

      2 months view = client without payments in the previous two months

      ##### Related Dashboard
      [Click here to access the Cohort Analysis Dashboard.](https://deel.cloud.looker.com/dashboards/340)
    row: 2
    col: 0
    width: 8
    height: 7
  - name: " (2)"
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: "#<center>Company size </center>"
    row: 44
    col: 0
    width: 24
    height: 2
  - name: " (3)"
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: "#<center>Key Churn & Retention Metrics </center>"
    row: 0
    col: 0
    width: 24
    height: 2
  - title: 'Waterfall for the last completed month: orgs'
    name: 'Waterfall for the last completed month: orgs'
    model: success
    explore: churn_and_retention_2mth
    type: looker_waterfall
    fields: [churn_and_retention_2mth.orgs_at_the_beginning_v2, churn_and_retention_2mth.churned_orgs_v2,
      churn_and_retention_2mth.new_orgs_v2]
    filters:
      churn_and_retention_2mth.analysed_month_month: 1 months ago for 1 months
    limit: 500
    up_color: false
    down_color: false
    total_color: false
    show_value_labels: true
    show_x_axis_ticks: true
    show_x_axis_label: false
    x_axis_scale: auto
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_gridlines: true
    color_application:
      collection_id: b43731d5-dc87-4a8e-b807-635bef3948e7
      palette_id: fb7bb53e-b77b-4ab6-8274-9d420d3d73f3
      options:
        steps: 5
    label_color: ["#000000"]
    leftAxisLabelVisible: false
    leftAxisLabel: ''
    rightAxisLabelVisible: false
    rightAxisLabel: ''
    smoothedBars: false
    isStepped: false
    orientation: automatic
    labelPosition: left
    percentType: total
    percentPosition: inline
    valuePosition: right
    labelColorEnabled: false
    labelColor: "#FFF"
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    size_to_fit: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    x_axis_label: Month
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    label_density: 25
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    hide_totals: false
    hide_row_totals: false
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 32
    col: 0
    width: 12
    height: 6
  - title: All retention & churn metrics per company size (PREVIOUS MONTH only)
    name: All retention & churn metrics per company size (PREVIOUS MONTH only)
    model: success
    explore: churn_and_retention_2mth
    type: looker_grid
    fields: [churn_and_retention_2mth.orgs_at_the_beginning_v2, churn_and_retention_2mth.new_orgs_v2,
      churn_and_retention_2mth.upsell_orgs_v2, churn_and_retention_2mth.downsell_orgs_v2, churn_and_retention_2mth.churned_orgs_v2,
      churn_and_retention_2mth.retained_orgs_v2, churn_and_retention_2mth.logo_retention_v2, churn_and_retention_2mth.mrr_at_the_beginning_v2,
      churn_and_retention_2mth.new_mrr_v2, churn_and_retention_2mth.upsell_mrr_v2, churn_and_retention_2mth.downsell_mrr_v2,
      churn_and_retention_2mth.churned_mrr_v2, churn_and_retention_2mth.retained_mrr_v2, churn_and_retention_2mth.mrr_retention_v2,
      churn_and_retention_2mth.net_revenue_retention_v2, organization.company_size]
    filters:
      churn_and_retention_2mth.analysed_month_month: 1 months ago for 1 months
    sorts: [organization.company_size]
    limit: 500
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: true
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
      churn_and_retention_2mth.churned_orgs_v2:
        is_active: false
        palette:
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: false
    series_text_format:
      churn_and_retention_2mth.net_revenue_retention_v2:
        bold: true
      churn_and_retention_2mth.mrr_retention_v2:
        bold: true
      churn_and_retention_2mth.logo_retention_v2:
        bold: true
    conditional_formatting: [{type: along a scale..., value: !!null '', background_color: "#1A73E8",
        font_color: !!null '', color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2,
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4, options: {steps: 5, constraints: {
              min: {type: minimum}, mid: {type: number, value: 0}, max: {type: maximum}},
            mirror: true, reverse: false, stepped: false}}, bold: false, italic: false,
        strikethrough: false, fields: [churn_and_retention_2mth.churned_orgs_v2]}, {type: along
          a scale..., value: !!null '', background_color: "#1A73E8", font_color: !!null '',
        color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2, palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4,
          options: {steps: 5, constraints: {min: {type: minimum}, mid: {type: median},
              max: {type: maximum}}, mirror: true, reverse: false, stepped: false}},
        bold: false, italic: false, strikethrough: false, fields: [churn_and_retention_2mth.logo_retention_v2,
          churn_and_retention_2mth.mrr_retention_v2]}]
    x_axis_gridlines: false
    y_axis_gridlines: true
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 46
    col: 0
    width: 24
    height: 5
  - title: 'Waterfall for the last completed month: revenue'
    name: 'Waterfall for the last completed month: revenue'
    model: success
    explore: churn_and_retention_2mth
    type: looker_waterfall
    fields: [churn_and_retention_2mth.mrr_at_the_beginning_v2, churn_and_retention_2mth.upsell_mrr_v2,
      churn_and_retention_2mth.downsell_mrr_v2, churn_and_retention_2mth.churned_mrr_v2, churn_and_retention_2mth.new_mrr_v2]
    filters:
      churn_and_retention_2mth.analysed_month_month: 1 months ago for 1 months
    limit: 500
    up_color: false
    down_color: false
    total_color: false
    show_value_labels: true
    show_x_axis_ticks: true
    show_x_axis_label: false
    x_axis_scale: auto
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_gridlines: true
    color_application:
      collection_id: b43731d5-dc87-4a8e-b807-635bef3948e7
      palette_id: fb7bb53e-b77b-4ab6-8274-9d420d3d73f3
      options:
        steps: 5
    label_color: ["#000000"]
    leftAxisLabelVisible: false
    leftAxisLabel: ''
    rightAxisLabelVisible: false
    rightAxisLabel: ''
    smoothedBars: false
    isStepped: false
    orientation: automatic
    labelPosition: left
    percentType: total
    percentPosition: inline
    valuePosition: right
    labelColorEnabled: false
    labelColor: "#FFF"
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    size_to_fit: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    x_axis_label: Month
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    label_density: 25
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    hide_totals: false
    hide_row_totals: false
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 32
    col: 12
    width: 12
    height: 6
  - title: Retention & churn metrics over time
    name: Retention & churn metrics over time
    model: success
    explore: churn_and_retention_2mth
    type: looker_grid
    fields: [churn_and_retention_2mth.orgs_at_the_beginning_v2, churn_and_retention_2mth.new_orgs_v2,
      churn_and_retention_2mth.upsell_orgs_v2, churn_and_retention_2mth.downsell_orgs_v2, churn_and_retention_2mth.churned_orgs_v2,
      churn_and_retention_2mth.retained_orgs_v2, churn_and_retention_2mth.logo_retention_v2, churn_and_retention_2mth.mrr_at_the_beginning_v2,
      churn_and_retention_2mth.new_mrr_v2, churn_and_retention_2mth.upsell_mrr_v2, churn_and_retention_2mth.downsell_mrr_v2,
      churn_and_retention_2mth.churned_mrr_v2, churn_and_retention_2mth.retained_mrr_v2, churn_and_retention_2mth.mrr_retention_v2,
      churn_and_retention_2mth.net_revenue_retention_v2, churn_and_retention_2mth.analysed_month_month]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    sorts: [churn_and_retention_2mth.analysed_month_month desc]
    limit: 500
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: true
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
      churn_and_retention_2mth.churned_orgs_v2:
        is_active: false
        palette:
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: false
    series_text_format:
      churn_and_retention_2mth.net_revenue_retention_v2:
        bold: true
      churn_and_retention_2mth.mrr_retention_v2:
        bold: true
      churn_and_retention_2mth.logo_retention_v2:
        bold: true
    conditional_formatting: [{type: along a scale..., value: !!null '', background_color: "#1A73E8",
        font_color: !!null '', color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2,
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4, options: {steps: 5, constraints: {
              min: {type: minimum}, mid: {type: number, value: 0}, max: {type: maximum}},
            mirror: true, reverse: false, stepped: false}}, bold: false, italic: false,
        strikethrough: false, fields: [churn_and_retention_2mth.churned_orgs_v2]}, {type: along
          a scale..., value: !!null '', background_color: "#1A73E8", font_color: !!null '',
        color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2, palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4,
          options: {steps: 5, constraints: {min: {type: minimum}, mid: {type: median},
              max: {type: maximum}}, mirror: true, reverse: false, stepped: false}},
        bold: false, italic: false, strikethrough: false, fields: [churn_and_retention_2mth.logo_retention_v2,
          churn_and_retention_2mth.mrr_retention_v2]}]
    x_axis_gridlines: false
    y_axis_gridlines: true
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 38
    col: 0
    width: 24
    height: 6
  - title: Logo/MRR/Net revenue retention per company size over time
    name: Logo/MRR/Net revenue retention per company size over time
    model: success
    explore: churn_and_retention_2mth
    type: looker_grid
    fields: [churn_and_retention_2mth.logo_retention_v2, organization.company_size, churn_and_retention_2mth.analysed_month_month,
      churn_and_retention_2mth.mrr_retention_v2, churn_and_retention_2mth.net_revenue_retention_v2]
    pivots: [organization.company_size]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    sorts: [organization.company_size, churn_and_retention_2mth.analysed_month_month desc]
    limit: 500
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: true
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
      churn_and_retention_2mth.churned_orgs_v2:
        is_active: false
        palette:
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: false
    series_text_format:
      churn_and_retention_2mth.net_revenue_retention_v2:
        bold: true
      churn_and_retention_2mth.mrr_retention_v2:
        bold: true
      churn_and_retention_2mth.logo_retention_v2:
        bold: true
    conditional_formatting: [{type: along a scale..., value: !!null '', background_color: "#1A73E8",
        font_color: !!null '', color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2,
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4, options: {steps: 5, constraints: {
              min: {type: minimum}, mid: {type: median}, max: {type: maximum}}, mirror: true,
            reverse: false, stepped: false}}, bold: false, italic: false, strikethrough: false,
        fields: [churn_and_retention_2mth.logo_retention_v2, churn_and_retention_2mth.mrr_retention_v2]}]
    x_axis_gridlines: false
    y_axis_gridlines: true
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2,
      organization.company_size___null - churn_and_retention_2mth.logo_retention_v2, N/A -
        churn_and_retention_2mth.logo_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 51
    col: 0
    width: 24
    height: 7
  - name: " (4)"
    type: text
    title_text: ''
    subtitle_text: ''
    body_text: "#<center>CSM </center>"
    row: 58
    col: 0
    width: 24
    height: 2
  - title: All retention & churn metrics per CSM (PREVIOUS MONTH only)
    name: All retention & churn metrics per CSM (PREVIOUS MONTH only)
    model: success
    explore: churn_and_retention_2mth
    type: looker_grid
    fields: [churn_and_retention_2mth.orgs_at_the_beginning_v2, churn_and_retention_2mth.new_orgs_v2,
      churn_and_retention_2mth.upsell_orgs_v2, churn_and_retention_2mth.downsell_orgs_v2, churn_and_retention_2mth.churned_orgs_v2,
      churn_and_retention_2mth.retained_orgs_v2, churn_and_retention_2mth.logo_retention_v2, churn_and_retention_2mth.mrr_at_the_beginning_v2,
      churn_and_retention_2mth.new_mrr_v2, churn_and_retention_2mth.upsell_mrr_v2, churn_and_retention_2mth.downsell_mrr_v2,
      churn_and_retention_2mth.churned_mrr_v2, churn_and_retention_2mth.retained_mrr_v2, churn_and_retention_2mth.mrr_retention_v2,
      churn_and_retention_2mth.net_revenue_retention_v2, customer_success_manager.user_name]
    filters:
      churn_and_retention_2mth.analysed_month_month: 1 months ago for 1 months
    sorts: [churn_and_retention_2mth.orgs_at_the_beginning_v2 desc]
    limit: 500
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: true
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
      churn_and_retention_2mth.churned_orgs_v2:
        is_active: false
        palette:
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: false
    series_text_format:
      churn_and_retention_2mth.net_revenue_retention_v2:
        bold: true
      churn_and_retention_2mth.mrr_retention_v2:
        bold: true
      churn_and_retention_2mth.logo_retention_v2:
        bold: true
    conditional_formatting: [{type: along a scale..., value: !!null '', background_color: "#1A73E8",
        font_color: !!null '', color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2,
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4, options: {steps: 5, constraints: {
              min: {type: minimum}, mid: {type: number, value: 0}, max: {type: maximum}},
            mirror: true, reverse: false, stepped: false}}, bold: false, italic: false,
        strikethrough: false, fields: [churn_and_retention_2mth.churned_orgs_v2]}, {type: along
          a scale..., value: !!null '', background_color: "#1A73E8", font_color: !!null '',
        color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2, palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4,
          options: {steps: 5, constraints: {min: {type: minimum}, mid: {type: median},
              max: {type: maximum}}, mirror: true, reverse: false, stepped: false}},
        bold: false, italic: false, strikethrough: false, fields: [churn_and_retention_2mth.logo_retention_v2,
          churn_and_retention_2mth.mrr_retention_v2]}]
    x_axis_gridlines: false
    y_axis_gridlines: true
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 60
    col: 0
    width: 24
    height: 6
  - title: Logo/MRR/Net revenue retention per CSM over time
    name: Logo/MRR/Net revenue retention per CSM over time
    model: success
    explore: churn_and_retention_2mth
    type: looker_grid
    fields: [churn_and_retention_2mth.logo_retention_v2, churn_and_retention_2mth.analysed_month_month,
      customer_success_manager.user_name, churn_and_retention_2mth.mrr_retention_v2, churn_and_retention_2mth.net_revenue_retention_v2]
    pivots: [churn_and_retention_2mth.analysed_month_month]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    sorts: [churn_and_retention_2mth.analysed_month_month desc, churn_and_retention_2mth.logo_retention_v2
        desc 0]
    limit: 500
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    limit_displayed_rows: false
    enable_conditional_formatting: true
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    series_labels:
      org_country.deel_region: Region
    series_cell_visualizations:
      churn_and_retention_2mth.orgs_at_the_beginning_v2:
        is_active: false
      churn_and_retention_2mth.logo_retention_v2:
        is_active: false
        value_display: false
      churn_and_retention_2mth.churned_orgs_v2:
        is_active: false
        palette:
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: false
    series_text_format:
      churn_and_retention_2mth.net_revenue_retention_v2:
        bold: true
      churn_and_retention_2mth.mrr_retention_v2:
        bold: true
      churn_and_retention_2mth.logo_retention_v2:
        bold: true
    conditional_formatting: [{type: along a scale..., value: !!null '', background_color: "#1A73E8",
        font_color: !!null '', color_application: {collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2,
          palette_id: 4a00499b-c0fe-4b15-a304-4083c07ff4c4, options: {steps: 5, constraints: {
              min: {type: minimum}, mid: {type: median}, max: {type: maximum}}, mirror: true,
            reverse: false, stepped: false}}, bold: false, italic: false, strikethrough: false,
        fields: [churn_and_retention_2mth.logo_retention_v2]}]
    x_axis_gridlines: false
    y_axis_gridlines: true
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    hidden_series: [NAM - churn_and_retention_2mth.net_revenue_retention_v2, EMEA - churn_and_retention_2mth.net_revenue_retention_v2,
      LATAM - churn_and_retention_2mth.net_revenue_retention_v2, APAC - churn_and_retention_2mth.net_revenue_retention_v2,
      organization.company_size___null - churn_and_retention_2mth.logo_retention_v2, N/A -
        churn_and_retention_2mth.logo_retention_v2]
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    hidden_points_if_no: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 66
    col: 0
    width: 24
    height: 8
  - title: Net revenue retention over time
    name: Net revenue retention over time
    model: success
    explore: churn_and_retention_2mth
    type: looker_column
    fields: [churn_and_retention_2mth.analysed_month_month, churn_and_retention_2mth.net_revenue_retention_v2,
      churn_and_retention_2mth.net_revenue_retention_v2]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    sorts: [churn_and_retention_2mth.analysed_month_month desc]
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
    point_style: circle_outline
    show_value_labels: true
    label_density: 25
    x_axis_scale: time
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    color_application:
      collection_id: 5591d8d1-6b49-4f8e-bafa-b874d82f8eb7
      palette_id: b88b6581-484a-4f48-b65b-6631648f867e
      options:
        steps: 5
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, maxValue: !!null '', minValue: !!null '',
        unpinAxis: false, tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    limit_displayed_rows_values:
      show_hide: hide
      first_last: first
      num_rows: 0
    label_value_format: 0.0%
    series_types: {}
    series_colors: {}
    series_labels:
      churn_and_retention_2mth.net_revenue_retention_v2: Net revenue retention (2 months)
    series_point_styles: {}
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    show_row_numbers: true
    transpose: false
    truncate_text: true
    size_to_fit: true
    series_cell_visualizations:
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: true
    table_theme: white
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_null_points: true
    interpolation: linear
    swap_axes: false
    hide_totals: false
    hide_row_totals: false
    defaults_version: 1
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 13
    col: 0
    width: 12
    height: 7
  - title: Logo & MRR retention (2 months) over time
    name: Logo & MRR retention (2 months) over time
    model: success
    explore: churn_and_retention_2mth
    type: looker_line
    fields: [churn_and_retention_2mth.analysed_month_month, churn_and_retention_2mth.logo_retention_v2,
      churn_and_retention_2mth.mrr_retention_v2]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    sorts: [churn_and_retention_2mth.analysed_month_month desc]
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
    point_style: circle_outline
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    color_application:
      collection_id: b43731d5-dc87-4a8e-b807-635bef3948e7
      palette_id: fb7bb53e-b77b-4ab6-8274-9d420d3d73f3
      options:
        steps: 5
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}], showLabels: true,
        showValues: true, maxValue: 1, minValue: 0.7, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    limit_displayed_rows_values:
      show_hide: hide
      first_last: first
      num_rows: 0
    hidden_series: []
    label_value_format: 0.0%
    series_types: {}
    series_labels:
      churn_and_retention_2mth.logo_retention_v2: Logo retention (2 months)
      churn_and_retention_2mth.mrr_retention_v2: MRR retention (2 months)
    series_point_styles: {}
    swap_axes: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 13
    col: 12
    width: 12
    height: 7
  - title: MRR churn (2 months)
    name: MRR churn (2 months)
    model: success
    explore: churn_and_retention_2mth
    type: single_value
    fields: [churn_and_retention_2mth.mrr_churn_v2]
    limit: 500
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 6
    col: 16
    width: 8
    height: 3
  - title: Logo retention (2 months)
    name: Logo retention (2 months)
    model: success
    explore: churn_and_retention_2mth
    type: single_value
    fields: [churn_and_retention_2mth.logo_retention_v2]
    limit: 500
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 3
    col: 8
    width: 8
    height: 3
  - title: Logo churn (2 months)
    name: Logo churn (2 months)
    model: success
    explore: churn_and_retention_2mth
    type: single_value
    fields: [churn_and_retention_2mth.logo_churn_v2]
    limit: 500
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 6
    col: 8
    width: 8
    height: 3
  - title: MRR retention (2 months)
    name: MRR retention (2 months)
    model: success
    explore: churn_and_retention_2mth
    type: single_value
    fields: [churn_and_retention_2mth.mrr_retention_v2]
    limit: 500
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 3
    col: 16
    width: 8
    height: 3
  - title: Net revenue retention (2 months)
    name: Net revenue retention (2 months)
    model: success
    explore: churn_and_retention_2mth
    type: single_value
    fields: [churn_and_retention_2mth.net_revenue_retention_v2]
    limit: 500
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_retention_v2,
            id: churn_and_retention_2mth.logo_retention_v2, name: Logo Retention}, {axisId: churn_and_retention_2mth.mrr_retention_v2,
            id: churn_and_retention_2mth.mrr_retention_v2, name: Mrr Retention}, {axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    x_axis_label: Month
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    series_types: {}
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 9
    col: 8
    width: 16
    height: 3
  - title: Logo churn (2 months) over time per segment
    name: Logo churn (2 months) over time per segment
    model: success
    explore: churn_and_retention_2mth
    type: looker_line
    fields: [churn_and_retention_2mth.analysed_month_month, organization.company_segment,
      churn_and_retention_2mth.logo_churn_v2]
    pivots: [organization.company_segment]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    filters: {}
    sorts: [churn_and_retention_2mth.analysed_month_month desc, organization.company_segment]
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
    point_style: circle_outline
    show_value_labels: true
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    show_null_points: true
    interpolation: linear
    color_application:
      collection_id: b43731d5-dc87-4a8e-b807-635bef3948e7
      palette_id: fb7bb53e-b77b-4ab6-8274-9d420d3d73f3
      options:
        steps: 5
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.logo_churn_v2,
            id: churn_and_retention_2mth.logo_churn_v2, name: Logo Churn}], showLabels: true,
        showValues: true, maxValue: !!null '', minValue: !!null '', unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    limit_displayed_rows_values:
      show_hide: hide
      first_last: first
      num_rows: 0
    hidden_series: [churn_and_retention_2mth.mrr_retention_v2]
    label_value_format: 0.0%
    series_types: {}
    series_labels:
      churn_and_retention_2mth.logo_retention_v2: Logo retention (2 months)
      churn_and_retention_2mth.mrr_retention_v2: MRR retention (2 months)
    series_point_styles: {}
    swap_axes: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: white
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: 12
    rows_font_size: 12
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    defaults_version: 1
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 20
    col: 12
    width: 12
    height: 6
  - title: Net revenue retention (2 months) over time per segment
    name: Net revenue retention (2 months) over time per segment
    model: success
    explore: churn_and_retention_2mth
    type: looker_column
    fields: [churn_and_retention_2mth.analysed_month_month, churn_and_retention_2mth.net_revenue_retention_v2,
      organization.company_segment]
    pivots: [organization.company_segment]
    fill_fields: [churn_and_retention_2mth.analysed_month_month]
    filters: {}
    sorts: [churn_and_retention_2mth.analysed_month_month desc, organization.company_segment]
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
    point_style: circle_outline
    show_value_labels: true
    label_density: 25
    x_axis_scale: time
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    color_application:
      collection_id: 5591d8d1-6b49-4f8e-bafa-b874d82f8eb7
      palette_id: b88b6581-484a-4f48-b65b-6631648f867e
      options:
        steps: 5
    y_axes: [{label: Retention rate, orientation: left, series: [{axisId: churn_and_retention_2mth.net_revenue_retention_v2,
            id: churn_and_retention_2mth.net_revenue_retention_v2, name: Net Revenue Retention}],
        showLabels: true, showValues: true, maxValue: !!null '', minValue: !!null '',
        unpinAxis: false, tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_label: Month
    limit_displayed_rows_values:
      show_hide: hide
      first_last: first
      num_rows: 0
    label_value_format: 0.0%
    series_types: {}
    series_colors: {}
    series_labels:
      churn_and_retention_2mth.net_revenue_retention_v2: Net revenue retention (2 months)
    series_point_styles: {}
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    show_row_numbers: true
    transpose: false
    truncate_text: true
    size_to_fit: true
    series_cell_visualizations:
      churn_and_retention_2mth.net_revenue_retention_v2:
        is_active: true
    table_theme: white
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_null_points: true
    interpolation: linear
    swap_axes: false
    hide_totals: false
    hide_row_totals: false
    defaults_version: 1
    hidden_fields: []
    listen:
      Analysed Month Date: churn_and_retention_2mth.analysed_month_date
      CSM Name: customer_success_manager.user_name
      Company Size: organization.company_size
      Source: organization.source
      Industry: organization.industry
      Is Fake Org (Yes / No): organization.is_fake_org
      Org Region: org_country.deel_region
      Org Country: org_country.country
      Company Segment: organization.company_segment
    row: 20
    col: 0
    width: 12
    height: 6
  - name: Aggregates Metrics
    type: text
    title_text: Aggregates Metrics
    subtitle_text: ''
    body_text: ''
    row: 2
    col: 8
    width: 16
    height: 1
  - name: " "
    type: text
    title_text: " "
    subtitle_text: ''
    body_text: ''
    row: 9
    col: 0
    width: 8
    height: 3
  - name: Metrics Over Time
    type: text
    title_text: Metrics Over Time
    subtitle_text: ''
    body_text: ''
    row: 12
    col: 0
    width: 24
    height: 1
  filters:
  - name: Analysed Month Date
    title: Analysed Month Date
    type: field_filter
    default_value: 12 month ago for 12 month
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: inline
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: churn_and_retention_2mth.analysed_month_date
  - name: CSM Name
    title: CSM Name
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: customer_success_manager.user_name
  - name: Company Size
    title: Company Size
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: organization.company_size
  - name: Source
    title: Source
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: organization.source
  - name: Industry
    title: Industry
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: organization.industry
  - name: Org Region
    title: Org Region
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: org_country.deel_region
  - name: Is Fake Org (Yes / No)
    title: Is Fake Org (Yes / No)
    type: field_filter
    default_value: 'No'
    allow_multiple_values: true
    required: false
    ui_config:
      type: button_toggles
      display: inline
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: organization.is_fake_org
  - name: Org Country
    title: Org Country
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: org_country.country
  - name: Company Segment
    title: Company Segment
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: inline
      options: []
    model: success
    explore: churn_and_retention_2mth
    listens_to_filters: []
    field: organization.company_segment
