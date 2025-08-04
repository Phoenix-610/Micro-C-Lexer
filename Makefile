all: a6it a6nit

a6it: it_220101103.l
	flex -o it_220101103.c it_220101103.l
	gcc -o a6it it_220101103.c -lfl

a6nit: nit_220101103.l
	flex -o nit_220101103.c nit_220101103.l
	gcc -o a6nit nit_220101103.c -lfl

run:
	./a6it < 220101103_test.mc
	./a6nit < 220101103_test.mc

clean:
	rm -f a6it a6nit it_220101103.c nit_220101103.c iterative_lexer_output.txt iterative_symbol_table.txt non_iterative_lexer_output.txt non_iterative_symbol_table.txt
