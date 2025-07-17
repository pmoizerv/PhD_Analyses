## Infer the DFE

### Check the models
First check the models and theiir nestedness with infer_dfe_fastdfe.py. This produces plots with CI for each model, plots that check each model for nesteddness and best likelihood in text. After you decide which parametrisation is the best and whether you need to specify fixed params, move on to the next step

### Run and plot
You do that with run_and_plot_dfe.py (smart name!). You also need a json with parametrisations (see run_and_plot_dfe.py for specification). Also this script plots ini groups (for example selfers vs outcrossers). You need to change the groups iif you want to.
