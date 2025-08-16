#!/usr/bin/env python
# -*- coding: utf-8 -*-

import sys
import os, sys
import argparse
from Bio import SeqIO

def main():

    data = dict()
    samples = read_samples(args.input)

    for sample in samples:
        rename(sample,data)
        read_fasta_per_sample(sample, data)
        
    genes = list(data)
    for gene in genes:
        gene_file = "{}_all.fasta".format(gene)
        with open(gene_file, "w") as f_out:
            for sample in samples:
                SeqIO.write(data[gene][sample], f_out, "fasta")
    print("{} genes".format(len(genes)))


def read_samples(in_file):

    samples = list()
    with open(in_file) as f_in:
        for l in f_in:
            if l.startswith('#'):
                continue
            samples.append(l.strip())
    print("{} samples from {}".format(len(samples), in_file))
    return samples


def rename(sample,data):
# Set the directories and files to use to iterate over all fasta files present in the folder 
    fasta_file = "{sample}_genes.fasta".format(sample=sample)
    fasta_file_out = "{sample}_named_genes.fasta".format(sample=sample)
# Open the fasta file 
    with open(fasta_file) as original, open(fasta_file_out, "w") as renamed : 
      for record in SeqIO.parse(original, "fasta"):
# Set the new record 
        gene_name = record.id.split(';')
        record.id = '_'.join([gene_name[0]])
        print(record.id)
# Write the new record and the new fasta file with this new record 
        SeqIO.write(record, renamed, 'fasta') 


def read_fasta_per_sample(sample, data):

    in_fasta = "{}_named_genes.fasta".format(sample)
    with open(in_fasta) as f_in:
        for record in SeqIO.parse(f_in, "fasta") :
            gene = record.id.replace('|', '_').replace('.', '_')
            if gene not in data:
                data[gene] = dict()
            record.id = sample
            record.description = ''
            data[gene][sample] = record


if __name__ == '__main__':
    description = """ reads fasta per sample and write fasta per gene """

    parser = argparse.ArgumentParser(description=description)
    parser.add_argument("-i", "--input", help="input list name")
    args = parser.parse_args()

    main() 


