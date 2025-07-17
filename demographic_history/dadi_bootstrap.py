import dadi

# The following is for folded spectr, modifies if necessasry
pop_ids = ['pop1','pop2']
ns = [50,32]
datafile = 'my_data.vcf.gz' # vcf with all the populations involved
indi = 'my_populations.indipop' # tab delimited file with one column with sample names and one with population names
# dd_subsample = dadi.Misc.make_data_dict_vcf(datafile, indi, subsample={'pop1': ns[0]//2, 'pop2': ns[1]//2}) # if you need to subsample the dd. Or you can skip if you don't
# fs_subsample = dadi.Spectrum.from_data_dict(dd_subsample, pop_ids, ns, polarized = True) # change to False for folded
Nboot, chunk_size = 10, 2e6
print('Input files ok, starting bootstraping. Be patient...')
boots_subsample = dadi.Misc.bootstraps_subsample_vcf(datafile, indi, subsample={'pop1': ns[0]//2, 'pop2': ns[1]//2}, Nboot=Nboot, chunk_size=chunk_size, pop_ids=pop_ids, polarized=True) # change to False for folded
print('Bootstrap done')

# Insert your model underneath - !should make a models.py file that you load it from!
def IM_nos(params, ns, pts):
        nu1,nu2,T,F1,F2= params
        xx = dadi.Numerics.default_grid(pts)
        phi = dadi.PhiManip.phi_1D(xx)
        phi = dadi.PhiManip.phi_1D_to_2D(xx, phi)
        phi = dadi.Integration.two_pops(phi, xx, T, nu1, nu2)
        fs = dadi.Spectrum.from_phi_inbreeding(phi, ns, (xx,xx), (F1, F2), (2,2))
        return fs

func_ex = dadi.Numerics.make_extrap_log_func(IM_nos)

#The optimised inference from the runs
popt=[1.30973989e-01, 4.60747786e-02, 8.20933637e-01, 6.42423476e-07, 8.80660488e-01]
pts_l = [80,100,120]
data_fs=dadi.Spectrum.from_file('pop1-pop2.sfs')
eps_values = [0.01, 0.001, 0.0001, 0.00001, 0.000001, 0.0000001] # This is relevant to the godambe thing. Smaller values are more computationally expensive

print(f'Optimised parameters were set. eps is set to {eps_values}. Starting godambe information matrix estimation...')

for eps in eps_values:
    uncerts_adj = dadi.Godambe.GIM_uncert(func_ex, pts_l, boots_subsample, popt, data_fs, eps=eps)

    # Print or store the results for each step size
    print('Optimized parameters:', popt)
    print(f'Estimated 95% uncerts (with step size {eps}):', 1.96 * uncerts_adj)
    print('Lower bounds of 95% confidence interval:', popt - 1.96 * uncerts_adj[:-1])
    print('Upper bounds of 95% confidence interval:', popt + 1.96 * uncerts_adj[:-1])
    print()

print('Godambe done. Starting fisher information matrix confidence estimation...')

for eps in eps_values:
    FIM_uncerts = dadi.Godambe.FIM_uncert(func_ex=func_ex, grid_pts=pts_l, p0=popt, data=data_fs)

    # Calculate 95% confidence intervals based on FIM uncertainties
    lower_bound_fim = popt - 1.96 * FIM_uncerts[:-1]
    upper_bound_fim = popt + 1.96 * FIM_uncerts[:-1]

    # Print or store the results
    print('Optimized parameters:', popt)
    print(f'Estimated 95% uncerts based on FIM (with step size {eps}):', 1.96 * FIM_uncerts)
    print('Lower bounds of 95% confidence interval:', lower_bound_fim)
    print('Upper bounds of 95% confidence interval:', upper_bound_fim)

print('Fisher done')
