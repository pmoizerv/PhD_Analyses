#!/usr/bin/env python3
import argparse
import os
import numpy as np
import dadi

def parse_args():
    parser = argparse.ArgumentParser(
        description="Compute a standard neutral model fit to one‐dimensional SFS files."
    )
    parser.add_argument(
        "fs_files",
        nargs="+",
        help="Paths to the .fs files (one per population)."
    )
    # For consistency, we include the flags but ignore them.
    parser.add_argument(
        "--p0", nargs="*", type=float,
        help="(Ignored) no free parameters for standard neutral."
    )
    parser.add_argument(
        "--lower-bound", nargs="*", type=float,
        help="(Ignored) no free parameters for standard neutral."
    )
    parser.add_argument(
        "--upper-bound", nargs="*", type=float,
        help="(Ignored) no free parameters for standard neutral."
    )
    return parser.parse_args()

def standard_neutral(_, ns, pts):
    """
    Standard neutral (constant-size) model without inbreeding: zero free parameters.
    ns: sample sizes
    pts: grid size for extrapolation
    """
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    fs = dadi.Spectrum.from_phi(phi, ns, (xx,))
    return fs

def main():
    args = parse_args()
    fs_files = args.fs_files

    # Verify every file exists
    for fn in fs_files:
        if not os.path.isfile(fn):
            raise FileNotFoundError(f"Cannot find file: {fn}")

    # Prepare results dict
    results = {}
    for fn in fs_files:
        pop_id = os.path.splitext(os.path.basename(fn))[0]
        results[f"{pop_id}_ll_model"] = -np.inf
        results[f"{pop_id}_theta0"]   = None
        results[f"{pop_id}_L_size"]   = None

    mutation_rate = 7.1e-9

    for iteration in range(500):
        for fn in fs_files:
            pop_id = os.path.splitext(os.path.basename(fn))[0]
            print("Start of analysis ____________________________________________________________________")
            print(f"Population: {pop_id}")

            data = dadi.Spectrum.from_file(fn)
            ns = data.sample_sizes

            pts_l = [80, 90, 100]
            func_ex = dadi.Numerics.make_extrap_log_func(standard_neutral)

            # Compute L_size from .fs file
            L_raw = np.loadtxt(fn, skiprows=1)
            if L_raw.ndim == 1:
                L_size = int(np.sum(L_raw))
            else:
                L_size = int(np.sum(L_raw[0]))

            model_fs = func_ex([], ns, pts_l)
            theta0 = dadi.Inference.optimal_sfs_scaling(model_fs, data)
            ll_model = dadi.Inference.ll_multinom(model_fs, data)
            AIC = -2 * ll_model  # Since k = 0
            BIC = -2 * ll_model  # Since k = 0 and log(n) * 0 = 0

            Ne_ref = theta0 / (4 * mutation_rate * L_size)

            print(f"Theta (θ₀) = {theta0:.5e}")
            print(f"Log-likelihood = {ll_model:.5f}")
            print(f"Total number of SNPs (L) = {L_size}")
            print(f"Nref (μ={mutation_rate:.1e}) = {Ne_ref:.2f}")
            print(f"AIC = {AIC:.2f}")
            print(f"BIC = {BIC:.2f}")

            print("__________________________________________________________________________")

            if ll_model > results[f"{pop_id}_ll_model"]:
                results[f"{pop_id}_ll_model"] = ll_model
                results[f"{pop_id}_theta0"]   = theta0
                results[f"{pop_id}_L_size"]   = L_size
                results[f"{pop_id}_AIC"] = AIC
                results[f"{pop_id}_BIC"] = BIC

            else:
                print(f"A better model already stored for {pop_id}.")

            print("End of this run ____________________________________________________\n")

    print("\n================ Final Results for Each Population ================\n")
    for fn in fs_files:
        pop_id = os.path.splitext(os.path.basename(fn))[0]
        ll_model = results[f"{pop_id}_ll_model"]
        theta0   = results[f"{pop_id}_theta0"]
        L_size   = results[f"{pop_id}_L_size"]
        AIC = results.get(f"{pop_id}_AIC")
        BIC = results.get(f"{pop_id}_BIC")
        Ne_ref = theta0 / (4 * mutation_rate * L_size)

        print(f"--- Population: {pop_id} ---")
        print(f"AIC: {AIC:.2f}")
        print(f"BIC: {BIC:.2f}")
        print(f"Final log-likelihood: {ll_model:.5f}")
        print(f"Final θ₀: {theta0:.5e}")
        print(f"Nref (μ={mutation_rate:.1e}): {Ne_ref:.2f}")
        print("**************************************************************\n")

if __name__ == "__main__":
    main()
