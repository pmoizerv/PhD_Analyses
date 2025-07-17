import fastdfe as fd
import argparse
import pandas as pd

def main():
    parser = argparse.ArgumentParser(description="Infer the DFE")

    # Add command-line arguments
    parser.add_argument('sfs', help='SFS with neutral and selected produced by fastDFE vcf parser')
    args = parser.parse_args()

    # Access the values of the arguments
    sfs_file = args.sfs

    sfs_full = fd.Spectra.from_file(sfs_file)
    sfs_neut = sfs_full.select('neutral')
    sfs_sel = sfs_full.select('selected')
    
    print(f"Include sample: {sfs_file}")

    inferences = []
    AIC = {}
    parametrizations = [
    fd.GammaExpParametrization(),
    fd.DiscreteParametrization(),
    fd.GammaDiscreteParametrization(),
    fd.DisplacedGammaParametrization(),
    fd.DiscreteFractionalParametrization()
    ]

    for p in parametrizations:
        inference = fd.BaseInference(
            sfs_neut, sfs_sel, n_runs=100, model=p, do_bootstrap=True, n_bootstraps=1000, n_bootstrap_retries = 5)
        inference.run()
        aic_inf = inference.likelihood
        par_num_mod = len(inference.param_names)
        AIcriterion = -2*aic_inf + 2*par_num_mod
        AIC[f'{p.__class__.__name__}_{sfs_file}'] = AIcriterion
        inference.plot_nested_models(file=f'{sfs_file}_nested_model_{p.__class__.__name__}_selection.png', show =False)
        # nested_lik = inference.compare_nested_models() # Have to find a clever way to get number of parameters for this. param_names gets all of them, regardless of whether they are fixed
        # for nlik in nested_lik[1].values:
            
        inferences.append(inference)

    lik_file_path = f'{sfs_file}_model_likelihood.txt'
    AIC_lists = {key: [value] for key, value in AIC.items()}
    df = pd.DataFrame.from_dict(AIC_lists)
    df.to_csv(lik_file_path, index=False)

    fd.Inference.plot_discretized(
    inferences=inferences,
    labels=[p.__class__.__name__ for p in parametrizations],
    show=False,
    file = f'{sfs_file}_model_selection.png'
    );
if __name__ == "__main__":
    main()
