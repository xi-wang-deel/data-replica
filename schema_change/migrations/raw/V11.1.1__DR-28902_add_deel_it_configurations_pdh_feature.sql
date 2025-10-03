-- V11.1.1__DR-28902_add_deel_it_configurations_pdh_feature.sql
merge into raw.data_team.manual_product_feature_ssot as target
    using (
        select UUID_STRING() as feature_uuid, 'deel_it_configurations' as product_item_name
        ) as source
    on target.product_item_name = source.product_item_name
    when not matched then
        insert (feature_uuid, product_item_name)
            values (source.feature_uuid, source.product_item_name)
;
