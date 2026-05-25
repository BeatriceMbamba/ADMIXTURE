cd Desktop 

# Move into the ADMIXTURE as the working directory
cd ADMIXTURE 

# List files in the directory to confirm inputs are present (.bed, .fam, .bim, .map)
ls

# Checking if PLINK is working and view help menu
./plink --help

# Running PLINK to perform LD pruning on variants
# - it scans SNPs in windows of 50
# - it then shifts the window by 10 SNPs each time
# - finally, it removes one SNP from any pair with r^2 > 0.1 (highly correlated)
# This produces a list of independent SNPs (into hapmap3_pruned.prune.in),
# This ensures ADMIXTURE runs on markers that are not in strong linkage disequilibrium.
./plink --bfile hapmap3 --indep-pairwise 50 10 0.1 --out hapmap3_pruned

# Perform LD pruning on the hapmap3.bed file:
# - The pruned SNP list (hapmap3_pruned.prune.in) will now be used for the ADMIXTURE run
# - Creating a new dataset hapmap3_ld with reduced linkage disequilibrium names hapmap3_ld
./plink --bfile hapmap3 --extract hapmap3_pruned.prune.in --make-bed --out hapmap3_ld

# Running ADMIXTURE with cross-validation for K = 1 to 5:
# - Looping over K values
# - And the saving output logs (log1.out, log2.out, etc.)
for K in 1 2 3 4 5; \
do ./admixture --cv hapmap3_ld.bed $K | tee log${K}.out; done

# Extracting CV error values from all log files,
# This also helps us to know the best K value to be used for plotting
grep -h CV log*.out

# Running ADMIXTURE at chosen K (in this case, K=3) to generate ancestry proportions that will be saved in a .Q file
./admixture hapmap3_ld.bed 3 

ls
