#!/usr/bin/env python3
import argparse
import os
import sys
import numpy as np
import dadi

def parse_args():
    parser = argparse.ArgumentParser(
        description="Fit a three‐epoch inbreeding model to one‐dimensional SFS files."
    )
    parser.add_argument(
        "fs_files",
        nargs="+",
        help="Paths to the .fs files (one per population)."
    )
    parser.add_argument(
        "--p0",
        nargs=5,
        type=float,
        metavar=("nuB", "nuF", "TB", "TF", "F"),
        required=True,
        help="Initial parameter guesses (5 values): nuB, nuF, TB, TF, F"
    )
    parser.add_argument(
        "--lower-bound",
        nargs=5,
        type=float,
        metavar=("nuB_lb", "nuF_lb", "TB_lb", "TF_lb", "F_lb"),
        required=True,
        help="Lower bounds (5 values) for nuB, nuF, TB, TF, F"
    )
    parser.add_argument(
        "--upper-bound",
        nargs=5,
        type=float,
        metavar=("nuB_ub", "nuF_ub", "TB_ub", "TF_ub", "F_ub"),
        required=True,
        help="Upper bounds (5 values) for nuB, nuF, TB, TF, F"
    )
    return parser.parse_args()

def three_epoch_inbreeding(params, ns, pts):
    """
    Demographic model: a three‐epoch history with inbreeding.
    Params: [nuB, nuF, TB, TF, F]
      - nuB: size during bottleneck (relative to Nref)
      - nuF: size after recovery (relative to Nref)
      - TB: duration of bottleneck (in units of 2*Nref generations)
      - TF: duration since recovery (in units of 2*Nref generations)
      - F: inbreeding coefficient
    ns: sample sizes
    pts: grid size for extrapolation
    """
    nuB, nuF, TB, TF, F = params

    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.Integration.one_pop(phi, xx, TB, nuB)
    phi = dadi.Integration.one_pop(phi, xx, TF, nuF)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx,), (F,), (2,))
    return fs

def main():
    args = parse_args()
    fs_files = args.fs_files
    p0 = args.p0
    lower = args.lower_bound
    upper = args.upper_bound

    if not (len(p0) == len(lower) == len(upper) == 5):
        print(
            "Error: --p0, --lower-bound, and --upper-bound must each have exactly 5 floats.",
            file=sys.stderr,
        )
        sys.exit(1)

    for fn in fs_files:
        if not os.path.isfile(fn):
            raise FileNotFoundError(f"Cannot find file: {fn}")

    results = {}
    for fn in fs_files:
        pop_id = os.path.splitext(os.path.basename(fn))[0]
        results[f"{pop_id}_ll_model"] = -np.inf
        results[f"{pop_id}_theta0"]   = None
        results[f"{pop_id}_L_size"]   = None
        results[f"{pop_id}_popt"]     = None
        results[f"{pop_id}_AIC"]      = None
        results[f"{pop_id}_BIC"]      = None

    mutation_rate = 7.1e-9

    for iteration in range(500):
        for fn in fs_files:
            pop_id = os.path.splitext(os.path.basename(fn))[0]
            print("Start of analysis ____________________________________________________________________")
            print(f"Population: {pop_id}")

            data = dadi.Spectrum.from_file(fn)
            ns = data.sample_sizes

            pts_l = [220, 200, 180]
            func = three_epoch_inbreeding

            func_ex = dadi.Numerics.make_extrap_log_func(func)
            p0_perturbed = dadi.Misc.perturb_params(
                p0,
                fold=2,
                upper_bound=upper,
                lower_bound=lower,
            )

            print("Beginning optimization ************************************************")
            popt = dadi.Inference.optimize_log(    # or log_fmin
                p0_perturbed,
                data,
                func_ex,
                pts_l,
                lower_bound=lower,
                upper_bound=upper,
                verbose=len(p0),
                maxiter=80,
                fixed_params=[None, None, None, None, None],
            )
            print("Finished optimization **************************************************")

            L_raw = np.loadtxt(fn, skiprows=1)
            if L_raw.ndim == 1:
                L_size = int(np.sum(L_raw))
            else:
                L_size = int(np.sum(L_raw[0]))

            model_fs = func_ex(popt, ns, pts_l)
            theta0 = dadi.Inference.optimal_sfs_scaling(model_fs, data)
            ll_model = dadi.Inference.ll_multinom(model_fs, data)

            Ne_ref = theta0 / (4 * mutation_rate * L_size)
            t_rec  = 2 * Ne_ref * popt[3]
            t_bot  = 2 * Ne_ref * popt[2]
            N_bot  = Ne_ref * popt[0]
            N_rec  = Ne_ref * popt[1]

            AIC = 2 * len(popt) - 2 * ll_model
            BIC = len(popt) * np.log(np.sum(ns)) - 2 * ll_model

            print(f"Theta (θ₀) = {theta0:.5e}")
            print(f"Log-likelihood = {ll_model:.5f}")
            print(f"Total number of SNPs (L) = {L_size}")
            print(f"Nref (μ={mutation_rate:.1e}) = {Ne_ref:.2f}")
            print(f"Time since bottleneck (generations) = {t_bot:.2f}")
            print(f"Time since recovery (generations) = {t_rec:.2f}")
            print(f"Bottleneck size (N_bot) = {N_bot:.2f}")
            print(f"Recovery size (N_rec) = {N_rec:.2f}")
            print(f"AIC = {AIC:.3f}")
            print(f"BIC = {BIC:.3f}")
            print(f"Optimal params [nuB, nuF, TB, TF, F] = {popt}")
            print("__________________________________________________________________________")

            if ll_model > results[f"{pop_id}_ll_model"]:
                results[f"{pop_id}_ll_model"] = ll_model
                results[f"{pop_id}_theta0"]   = theta0
                results[f"{pop_id}_L_size"]   = L_size
                results[f"{pop_id}_popt"]     = popt
                results[f"{pop_id}_AIC"]      = AIC
                results[f"{pop_id}_BIC"]      = BIC
            else:
                print(f"A better model already stored for {pop_id}.")

            print("End of this optimization run ____________________________________________________\n")

    print("\n================ Final Results for Each Population ================\n")
    for fn in fs_files:
        pop_id = os.path.splitext(os.path.basename(fn))[0]
        ll_model = results[f"{pop_id}_ll_model"]
        theta0   = results[f"{pop_id}_theta0"]
        L_size   = results[f"{pop_id}_L_size"]
        popt     = results[f"{pop_id}_popt"]
        AIC      = results[f"{pop_id}_AIC"]
        BIC      = results[f"{pop_id}_BIC"]

        Ne_ref = theta0 / (4 * mutation_rate * L_size)
        t_bot  = 2 * Ne_ref * popt[2]
        t_rec  = 2 * Ne_ref * popt[3]
        N_bot  = Ne_ref * popt[0]
        N_rec  = Ne_ref * popt[1]

        print(f"--- Population: {pop_id} ---")
        print(f"Final log-likelihood: {ll_model:.5f}")
        print(f"Final θ₀: {theta0:.5e}")
        print(f"Final optimal params [nuB, nuF, TB, TF, F]: {popt}")
        print(f"Time since bottleneck (generations): {t_bot:.2f}")
        print(f"Time since recovery (generations): {t_rec:.2f}")
        print(f"Nref (μ={mutation_rate:.1e}): {Ne_ref:.2f}")
        print(f"Bottlenecked population size (N_bot): {N_bot:.2f}")
        print(f"Recovery population size (N_rec): {N_rec:.2f}")
        print(f"AIC = {AIC:.3f}")
        print(f"BIC = {BIC:.3f}")
        print("**************************************************************\n")

if __name__ == "__main__":
    main()
