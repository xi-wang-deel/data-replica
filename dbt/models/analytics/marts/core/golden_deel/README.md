# Golden Deel Models

## Architecture Overview

![golden_deel_models_architecture](https://github.com/user-attachments/assets/487f35b3-ca8f-4227-b729-905de94b4799)

## Models List

| Model                              | Contains custom domain logic? | Description                                                                                                                                                       |
|:-----------------------------------|:-----------------------------:|-------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `int_organization_gd_features`     |               ✅               | Base model which is the source of truth for all downstream Golden Deel models. <br/> Built on top of `int_organization_product_features_usage_monthly` PDH model. |
| `int_gd_csm_scoring`               |               ✅               | Attributes points to features, and creates features categories                                                                                                    |
| `int_golden_deel`                  |               ❌               | Merge info from `int_organization_gd_features` and `int_gd_csm_scoring`                                                                                           |
| `int_golden_deel_history`          |               ❌               | Incremental model that builds historical data. Should not be full-refreshed.                                                                                      |
| `int_golden_deel_history_deduped`  |               ❌               | Dedupes previous model (duplicates are created if incremental model is run several times a day).                                                                  |
| `golden_deel`                      |               ❌               | Analytics model built on top of `int_golden_deel`.                                                                                                                |
| `golden_deel_max_adoption_per_org` |               ❌               | Aggregated version of `int_golden_deel_history_deduped` at the organization grain.                                                                                |
| `golden_deel_history`              |               ❌               | Analytics incremental model built on top of `int_golden_deel_history_deduped`. <br/> Contains adoption fields based on past organizations’ points.                |

## Future Improvements

This architecture works well for our current usage, however it might be evolving in the future.
[Here is a doc](https://docs.google.com/document/d/1eVTzQ3bV0hX8-mKDiaKmipB_mygvnRmD8BniHeg5UyA/edit?tab=t.0#heading=h.81q6l6mautmx)
that proposes a new architecture to be implemented in the future
