RSCRIPT := Rscript --vanilla
QUARTO := quarto

EXTERNAL := data/external/10k_word_counts.csv
GENERATED := data/generated/word_counts_clean.rds
RESULTS := output/rct-project-template-results.rds
PAPER_BASENAME := rct-project-template-paper.pdf
PAPER := output/$(PAPER_BASENAME)
SOURCE := doc/paper.qmd

.PHONY: all clean

all: $(PAPER)

$(GENERATED): code/R/prep_data.R $(EXTERNAL)
	mkdir -p data/generated
	$(RSCRIPT) $<

$(RESULTS): code/R/run_analysis.R $(GENERATED)
	mkdir -p output
	$(RSCRIPT) $<

$(PAPER): $(SOURCE) $(RESULTS)
	rm -rf .quarto doc/.quarto
	cd doc && $(QUARTO) render paper.qmd --to pdf --output $(PAPER_BASENAME)
	rm -f paper.tex paper.log paper.aux paper.out paper.knit.md
	rm -f $(PAPER_BASENAME)
	rm -f texput.log doc/texput.log
	rm -f doc/paper.tex doc/paper.log doc/paper.aux doc/paper.out doc/paper.knit.md doc/paper.fff doc/paper.ttt

clean:
	rm -rf .quarto doc/.quarto
	rm -f $(GENERATED) $(RESULTS) $(PAPER)
	rm -f paper.tex paper.log paper.aux paper.out paper.knit.md
	rm -f texput.log doc/texput.log
	rm -f doc/paper.tex doc/paper.log doc/paper.aux doc/paper.out doc/paper.knit.md doc/paper.fff doc/paper.ttt