SPECS := $(wildcard tests/*_spec.lua)

test:
	@for spec in $(SPECS); do \
		nvim --headless -u tests/minimal_init.lua \
			-c "PlenaryBustedFile $$spec"; \
	done
