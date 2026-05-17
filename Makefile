NAME := ft_turing
DEPS := dune yojson

.PHONY: all deps clean fclean re

all: deps
	@eval "$$(opam env)" && dune build src/main.exe src/main.bc
	@rm -f $(NAME)
	@cp _build/default/src/main.exe $(NAME)

deps:
	@command -v opam >/dev/null 2>&1 || (echo "opam is required" && exit 1)
	@eval "$$(opam env)" && for dep in $(DEPS); do \
		opam list --installed --short $$dep 2>/dev/null | grep -qx $$dep || opam install -y $$dep; \
	done

clean:
	@eval "$$(opam env)" && dune clean

fclean: clean
	@rm -f $(NAME)

re: fclean all
