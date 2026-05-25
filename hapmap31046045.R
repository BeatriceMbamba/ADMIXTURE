# Loading the ADMIXTURE Q file
tbl <- read.table("hapmap3_ld.3.Q")

# Loading the fam file (to get sample IDs)
fam <- read.table("hapmap3.fam")

# Load metadata from the TSV file
metadata <- read.table("igsr_samples-2.tsv", header=TRUE, sep="\t")

# Match fam sample IDs to population names
# This matches the sample ID numbers in the second column of the fam file to the corresponding population nam in the TSV
# Its ensuring that every row in the .Q file is correctly labeled with its population in the TSV
population_name <- metadata$Population.name[match(fam$V2, metadata$Sample.name)]
population_code <- metadata$Population.code[match(fam$V2, metadata$Sample.name)]
head(population_code)

# Reorder individuals by population 
# This is to make the populations appear in contigous blocks
# That meand the stacked bars will appear in blocks and not scattered
ord <- order(population_name)
tbl_ord <- tbl[ord, ]

# This ensure that the order of population names matches the way individuals are also ordered
population_name_ord <- population_name[ord]

# This also ensures the order of population names matches order or individuals as above
# This is now for the population codes instead of full names
population_code_ord <- population_code[ord]


# Defining cluster colors (to be interpreted as superpopulations in the plot)
# Its just ensuring that each individual bar is the same across individuals of different ancestry
cluster_colors <- c("red","green","blue") 

# Adjust margins so labels and legend fit
par(mar=c(8,4,4,8))  # bottom, left, top, right

# Plot ancestry proportions, suppressing default axes
bp <- barplot(t(as.matrix(tbl_ord)),
        col = cluster_colors,
        xlab = "Individuals",
        ylab = "Ancestry",
        main = "Haplotype Mapping by ADMIXTURE (K = 3)",
        border = NA,
        space = 0,
        axes = FALSE,
        names.arg = rep("", nrow(tbl_ord)))

# Adding the y-axis back
axis(2)

# Adding population names under each bar / population
axis(1,
     at = bp,                
     labels = population_code_ord,
     las = 2,               
     cex.axis = 0.5,        
     tick = FALSE)

# Adding the legend / key on the right side of the plot

legend("bottomleft",
       inset = c(0.975,0),   # pushes the legend outside plot area
       xpd = NA,           
       legend = c("American","African","European"),
       fill = cluster_colors,
       title = expression(bold("Super-Populations")),
       bty = "n")



legend("topright",
       inset = c(-0.35, 0),  
       xpd = NA,            
       legend = c(expression(bold("Population Key")),
                  "YRI: Yoruba (Africa)",
                  "CEU: Utah (Europe)",
                  "ASW: African-American",
                  "MXL: Mexican Ancestry"),
       bty = "n",          
       cex = 0.7,           
       adj = c(0, 0.5))     

