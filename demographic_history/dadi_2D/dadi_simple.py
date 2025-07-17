#!/usr/bin/env python3
import argparse
import os
import sys
import numpy as np
import dadi

#
# 1) Demographic model definitions (all include two inbreeding coefficients F1, F2)
#

def split_growth(params, ns, pts):
    """
    Model: split → exponential growth in both daughter pops, with inbreeding.
    Params: [nu1, nu2, T, F1, F2]
    """
    nu1, nu2, T, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    nu1_func = lambda t: np.exp(np.log(nu1) * (t / T))
    nu2_func = lambda t: np.exp(np.log(nu2) * (t / T))
    phi = dadi.Integration.two_pops(phi, xx, T, nu1_func, nu2_func)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def split_growth_S(params, ns, pts):
    """
    Model: split → growth proportional to s and (1-s), with inbreeding.
    Params: [s, nu1, nu2, T, F1, F2]
    """
    s, nu1, nu2, T, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    nu1_func = lambda t: s * ((nu1 / s) ** (t / T))
    nu2_func = lambda t: (1.0 - s) * ((nu2 / (1.0 - s)) ** (t / T))
    phi = dadi.Integration.two_pops(phi, xx, T, nu1_func, nu2_func)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def split_no_growth(params, ns, pts):
    """
    Model: simple split, then constant sizes thereafter, with inbreeding.
    Params: [nu1, nu2, T, F1, F2]
    """
    nu1, nu2, T, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    phi = dadi.Integration.two_pops(phi, xx, T, nu1, nu2)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def split_two_epoch(params, ns, pts):
    """
    Model: split → epoch1 (nu1, nu2) → epoch2 (nu1a, nu2a), with inbreeding.
    Params: [nu1, nu2, nu1a, nu2a, F1, F2, T1, T2]
    """
    nu1, nu2, nu1a, nu2a, F1, F2, T1, T2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    phi = dadi.Integration.two_pops(phi, xx, T1, nu1=nu1, nu2=nu2)
    phi = dadi.Integration.two_pops(phi, xx, T2, nu1=nu1a, nu2=nu2a)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def no_mig_size(params, ns, pts):
    """
    Model: split with no migration, then size change with no migration, with inbreeding.
    Params: [nu1a, nu2a, nu1b, nu2b, T1, T2, F1, F2]
    """
    nu1a, nu2a, nu1b, nu2b, T1, T2, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    # first epoch: after split, constant sizes nu1a, nu2a, no migration
    phi = dadi.Integration.two_pops(phi, xx, T1, nu1a, nu2a, m12=0, m21=0)
    # second epoch: size change to nu1b, nu2b, still no migration
    phi = dadi.Integration.two_pops(phi, xx, T2, nu1b, nu2b, m12=0, m21=0)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def founder_nomig(params, ns, pts):
    """
    Model: split into two pops (no migration), pop2 grows exponentially, pop1 constant, with inbreeding.
    Params: [nu2, T, s, F1, F2]
      - s: initial fraction to pop2; pop1 = 1-s
      - nu2: final size of pop2 after growth
      - T: time since split (2*Nref units)
      - F1, F2: inbreeding coefficients
    """
    nu2, T, s, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    nu2_func = lambda t: s * ((nu2 / s) ** (t / T))
    phi = dadi.Integration.two_pops(phi, xx, T, nu1=1.0 - s, nu2=nu2_func, m12=0, m21=0)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

def vic_nomig(params, ns, pts):
    """
    Model: split into two populations, no migration, with inbreeding.
    Params: [T, s, F1, F2]
    - T: time of split (in 2*Nref units)
    - s: Fraction of Nref that goes to population 2 (nu2 = s, nu1 = 1 - s)
    - F1, F2: Inbreeding coefficients for populations 1 and 2
    """
    T, s, F1, F2 = params
    xx = dadi.Numerics.default_grid(pts)
    phi = dadi.PhiManip.phi_1D(xx)
    phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
    phi = dadi.Integration.two_pops(phi, xx, T, nu1=1-s, nu2=s, m12=0, m21=0)
    fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx, xx), (F1, F2), (2, 2))
    return fs

#
# 2) Map model‐names (strings) → (function, number_of_parameters)
#

MODEL_FUNCS = {
    "split_growth":     (split_growth,     5),
    "split_growth_S":   (split_growth_S,   6),
    "split_no_growth":  (split_no_growth,  5),
    "split_two_epoch":  (split_two_epoch,  8),
    "no_mig_size":      (no_mig_size,      8),
    "founder_nomig":    (founder_nomig,    5),
    "vic_nomig":        (vic_nomig,        4),
}

#
# 3) Argument parsing
#

def parse_args():
    p = argparse.ArgumentParser(
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
        description="""
        Fit one or more two‐population (2D) demographic models with inbreeding
        to precomputed, two‐dimensional SFS files.  You must supply the SFS files
        (no VCF parsing).  Optionally, you can fix inbreeding coefficients from the command line.
        """
    )

    # 3.a) Populations and file naming
    p.add_argument(
        "--populations", "-P",
        nargs="+",
        required=True,
        help="List of population names. Each should correspond to an existing SFS file <prefix><pop><suffix>."
    )
    p.add_argument(
        "--input-prefix", "-I",
        required=True,
        help="Directory/prefix for per‐population SFS files.  E.g. '/path/to/spectra/'."
    )
    p.add_argument(
        "--input-suffix", "-S",
        default="_low_G_low_R2_AA.fs",
        help="Suffix for SFS files.  E.g. if files are named 'abisko_low_G_low_R2_AA.fs', pass '_low_G_low_R2_AA.fs'."
    )

    # 3.b) Which models to run
    choices = list(MODEL_FUNCS.keys()) + ["split_growth_S_set"]
    p.add_argument(
        "--models", "-M",
        nargs="+",
        required=True,
        choices=choices,
        help=(
            "Which demographic models to fit.  "
            "Choices: " + ", ".join(choices) + ".\n"
            "'split_growth_S_set' is a special variant of 'split_growth_S' with s fixed at 0.85."
        )
    )

    # 3.c) Per‐model p0/lower/upper
    for model_name, (_, dim) in MODEL_FUNCS.items():
        p.add_argument(
            f"--p0-{model_name}",
            nargs=dim,
            type=float,
            metavar=("p" + str(i+1) for i in range(dim)),
            help=f"Initial guess (p0) for model '{model_name}', {dim} floats."
        )
        p.add_argument(
            f"--lower-{model_name}",
            nargs=dim,
            type=float,
            metavar=("lb" + str(i+1) for i in range(dim)),
            help=f"Lower bounds for model '{model_name}', {dim} floats."
        )
        p.add_argument(
            f"--upper-{model_name}",
            nargs=dim,
            type=float,
            metavar=("ub" + str(i+1) for i in range(dim)),
            help=f"Upper bounds for model '{model_name}', {dim} floats."
        )
        # Option to fix inbreeding for that model
        p.add_argument(
            f"--fixinbreed-{model_name}",
            nargs=2,
            type=float,
            metavar=("F1","F2"),
            help=f"If provided, fixes inbreeding [F1, F2] for model '{model_name}'."
        )

    # 3.d) Special for split_growth_S_set
    #      Only 5 free parameters: [nu1, nu2, T, F1, F2], with s fixed=0.85
    p.add_argument(
        "--p0-split_growth_S_set",
        nargs=5,
        type=float,
        metavar=("nu1","nu2","T","F1","F2"),
        help="Initial guess (p0) for 'split_growth_S_set': 5 floats."
    )
    p.add_argument(
        "--lower-split_growth_S_set",
        nargs=5,
        type=float,
        metavar=("lb_nu1","lb_nu2","lb_T","lb_F1","lb_F2"),
        help="Lower bounds for 'split_growth_S_set': 5 floats."
    )
    p.add_argument(
        "--upper-split_growth_S_set",
        nargs=5,
        type=float,
        metavar=("ub_nu1","ub_nu2","ub_T","ub_F1","ub_F2"),
        help="Upper bounds for 'split_growth_S_set': 5 floats."
    )
    p.add_argument(
        "--fixinbreed-split_growth_S_set",
        nargs=2,
        type=float,
        metavar=("F1","F2"),
        help="If provided, fixes [F1,F2] for 'split_growth_S_set' (s is already fixed to 0.85)."
    )

    # 3.e) General optimization options
    p.add_argument(
        "--nreps", "-R",
        type=int,
        default=5,
        help="Number of independent perturbation+optimize runs per population×model."
    )
    p.add_argument(
        "--maxiter", "-N",
        type=int,
        default=30,
        help="Max iterations for each optimizer call (optimize_log_fmin)."
    )
    p.add_argument(
        "--seed", "-Z",
        type=int,
        default=None,
        help="Random seed for perturbations."
    )

    return p.parse_args()


#
# 4) Main driver
#

def main():
    args = parse_args()

    if args.seed is not None:
        np.random.seed(args.seed)

    # Verify that SFS files exist
    for pop in args.populations:
        fs_path = os.path.join(args.input_prefix, pop + args.input_suffix)
        if not os.path.isfile(fs_path):
            print(f"Error: Missing SFS file for population '{pop}': {fs_path}", file=sys.stderr)
            sys.exit(1)

    # Prepare results container
    # Key: "pop__model", Value: dict with best ll, theta0, popt, AIC, BIC, L_size
    best_results = {}
    for pop in args.populations:
        for model_name in args.models:
            key = f"{pop}__{model_name}"
            best_results[key] = {
                "ll":     -np.inf,
                "theta0": None,
                "popt":   None,
                "AIC":    None,
                "BIC":    None,
                "L_size": None
            }

    # Iterate populations × models
    for pop in args.populations:
        fs_path = os.path.join(args.input_prefix, pop + args.input_suffix)
        data = dadi.Spectrum.from_file(fs_path)
        ns = data.sample_sizes
        pts_l = [80, 100, 120]

        for model_name in args.models:
            # Determine function and number of parameters
            if model_name == "split_growth_S_set":
                func = split_growth_S
                n_free = 6  # [s, nu1, nu2, T, F1, F2], but s will be fixed to 0.85
                # Check that user provided p0/lower/upper for the 5 free params (nu1,nu2,T,F1,F2)
                p0_five  = getattr(args, "p0_split_growth_S_set", None)
                lb_five  = getattr(args, "lower_split_growth_S_set", None)
                ub_five  = getattr(args, "upper_split_growth_S_set", None)
                fix_inb = getattr(args, "fixinbreed_split_growth_S_set", None)
                if p0_five is None or lb_five is None or ub_five is None:
                    print(
                        "Error: for model 'split_growth_S_set', you must supply:\n"
                        "  --p0-split_growth_S_set 5floats\n"
                        "  --lower-split_growth_S_set 5floats\n"
                        "  --upper-split_growth_S_set 5floats",
                        file=sys.stderr
                    )
                    sys.exit(1)
                # Build full p0/lower/upper by inserting s=0.85 at index 0
                p0_base    = [0.85] + list(p0_five)
                lower_base = [0.85] + list(lb_five)
                upper_base = [0.85] + list(ub_five)
                # Build fixed_params list of length=6
                fixed_params = [0.85, None, None, None, None, None]
                if fix_inb is not None:
                    F1_val, F2_val = fix_inb
                    fixed_params[-2] = F1_val
                    fixed_params[-1] = F2_val

            else:
                if model_name not in MODEL_FUNCS:
                    print(f"Unknown model '{model_name}'.", file=sys.stderr)
                    sys.exit(1)
                func, n_free = MODEL_FUNCS[model_name]
                p0_base    = getattr(args, f"p0_{model_name}", None)
                lower_base = getattr(args, f"lower_{model_name}", None)
                upper_base = getattr(args, f"upper_{model_name}", None)
                fix_inb    = getattr(args, f"fixinbreed_{model_name}", None)

                if p0_base is None or lower_base is None or upper_base is None:
                    print(
                        f"Error: for model '{model_name}', you must supply:\n"
                        f"  --p0-{model_name} {n_free} floats\n"
                        f"  --lower-{model_name} {n_free} floats\n"
                        f"  --upper-{model_name} {n_free} floats",
                        file=sys.stderr
                    )
                    sys.exit(1)

                p0_base    = list(p0_base)
                lower_base = list(lower_base)
                upper_base = list(upper_base)
                fixed_params = None
                if fix_inb is not None:
                    F1_val, F2_val = fix_inb
                    # Build a fixed_params list of length n_free, all None except last two
                    fixed_params = [None] * n_free
                    fixed_params[-2] = F1_val
                    fixed_params[-1] = F2_val

            # Now run multiple replicates
            key_base = f"{pop}__{model_name}"
            for rep_i in range(args.nreps):
                func_ex = dadi.Numerics.make_extrap_log_func(func)
                p0_pert = dadi.Misc.perturb_params(
                    p0_base,
                    fold=1,
                    upper_bound=upper_base,
                    lower_bound=lower_base
                )
                print(f"[{pop} | {model_name} | rep {rep_i+1}/{args.nreps}]  p0_pert = {p0_pert}")

                popt = dadi.Inference.optimize_log_fmin(
                    p0_pert,
                    data,
                    func_ex,
                    pts_l,
                    lower_bound=lower_base,
                    upper_bound=upper_base,
                    verbose=len(p0_base),
                    maxiter=args.maxiter,
                    fixed_params=fixed_params
                )

                # Compute L_size from the .fs file (skip header)
                L_raw = np.loadtxt(fs_path, skiprows=1)
                L_size = int(np.sum(L_raw[0])) if L_raw.ndim > 1 else int(np.sum(L_raw))

                model_fs = func_ex(popt, ns, pts_l)
                theta0   = dadi.Inference.optimal_sfs_scaling(model_fs, data)
                ll_model = dadi.Inference.ll_multinom(model_fs, data)

                mutation_rate = 7.1e-9
                Ne_ref = theta0 / (4 * mutation_rate * L_size)

                AIC = 2 * len(popt) - 2 * ll_model
                BIC = len(popt) * np.log(ns[0] + ns[1]) - 2 * ll_model

                print(f"    → ll = {ll_model:.5f}, θ₀ = {theta0:.5e}, Ne_ref = {Ne_ref:.2f}, AIC = {AIC:.3f}, BIC = {BIC:.3f}")

                # Update best
                base = best_results[key_base]
                if ll_model > base["ll"]:
                    base["ll"]      = ll_model
                    base["theta0"]  = theta0
                    base["popt"]    = popt
                    base["AIC"]     = AIC
                    base["BIC"]     = BIC
                    base["L_size"]  = L_size

    # 5) Final summary
    print("\n================ Final Results ================\n")
    for pop in args.populations:
        for model_name in args.models:
            key_base = f"{pop}__{model_name}"
            res = best_results[key_base]
            ll   = res["ll"]
            θ0   = res["theta0"]
            popt = res["popt"]
            Ls   = res["L_size"]
            AIC  = res["AIC"]
            BIC  = res["BIC"]
            Ne_ref = θ0 / (4 * 7.1e-9 * Ls)

            print(f"{pop} | {model_name}")
            print(f"  ll = {ll:.5f}, θ₀ = {θ0:.5e}, L = {Ls}, Ne_ref = {Ne_ref:.2f}")
            # Compute and print times / sizes depending on model
            if model_name in ["split_growth", "split_no_growth"]:
                t_split = 2 * Ne_ref * popt[2]
                N1 = Ne_ref * popt[0]
                N2 = Ne_ref * popt[1]
                print(f"  T_split (gen) = {t_split:.2f}, N1 = {N1:.2f}, N2 = {N2:.2f}")
            elif model_name == "split_growth_S":
                t_split = 2 * Ne_ref * popt[3]
                s_val = popt[0]
                N1 = Ne_ref * popt[1]
                N2 = Ne_ref * popt[2]
                print(f"  s = {s_val:.3f}, T_split (gen) = {t_split:.2f}, N1 = {N1:.2f}, N2 = {N2:.2f}")
            elif model_name == "split_growth_S_set":
                # popt = [s=0.85, nu1, nu2, T, F1, F2]
                t_split = 2 * Ne_ref * popt[3]
                N1 = Ne_ref * popt[1]
                N2 = Ne_ref * popt[2]
                print(f"  s (fixed) = 0.85, T_split (gen) = {t_split:.2f}, N1 = {N1:.2f}, N2 = {N2:.2f}")
            elif model_name == "split_two_epoch":
                t1 = 2 * Ne_ref * popt[6]
                t2 = 2 * Ne_ref * popt[7]
                N10 = Ne_ref * popt[0]
                N20 = Ne_ref * popt[1]
                N1a = Ne_ref * popt[2]
                N2a = Ne_ref * popt[3]
                print(f"  T1 (gen) = {t1:.2f}, T2 (gen) = {t2:.2f}")
                print(f"  Initial N1 = {N10:.2f}, Initial N2 = {N20:.2f}")
                print(f"  Second epoch N1a = {N1a:.2f}, N2a = {N2a:.2f}")
            elif model_name == "vic_nomig":
                # popt = [T, s, F1, F2]
                t = 2 * Ne_ref * popt[0]
                s = popt[1]
                Nu1 = 1 - s
                Nu2 = s
                F1 = popt[2]
                F2 = popt[3]
                N1 = Ne_ref * Nu1
                N2 = Ne_ref * Nu2
                print(f"  T (gen) = {t:.2f}")
                print(f"  N1 = {N1:.2f}, N2 = {N2:.2f}")
                print(f"  Inbreeding coefficients: F1 = {F1:.3f}, F2 = {F2:.3f}")
            elif model_name == "no_mig_size":
                # popt = [nu1a, nu2a, nu1b, nu2b, T1, T2, F1, F2]
                t1 = 2 * Ne_ref * popt[4]
                t2 = 2 * Ne_ref * popt[5]
                N1a = Ne_ref * popt[0]
                N2a = Ne_ref * popt[1]
                N1b = Ne_ref * popt[2]
                N2b = Ne_ref * popt[3]
                print(f"  T1 (gen) = {t1:.2f}, T2 (gen) = {t2:.2f}")
                print(f"  N1 after split = {N1a:.2f}, N2 after split = {N2a:.2f}")
                print(f"  N1 after change = {N1b:.2f}, N2 after change = {N2b:.2f}")
            elif model_name == "founder_nomig":
                # popt = [nu2, T, s, F1, F2]
                t_split = 2 * Ne_ref * popt[1]
                s_val = popt[2]
                N1 = Ne_ref * (1.0 - s_val)
                N2 = Ne_ref * popt[0]
                print(f"  s = {s_val:.3f}, T_split (gen) = {t_split:.2f}, N1 = {N1:.2f}, N2 = {N2:.2f}")
            else:
                print("  [No specific summary computed for this model]")
            print(f"  AIC = {AIC:.3f}, BIC = {BIC:.3f}")
            print(f"  popt = {popt}\n")

    print("_________________END_________________")

if __name__ == "__main__":
    main()
