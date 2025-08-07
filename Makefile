game.o: game.asm 
	nasm -felf64 -g -F dwarf game.asm 

out: game.o
	ld -o out game.o

