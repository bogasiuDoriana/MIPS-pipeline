

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_unsigned.ALL;

entity MEM is
    Port ( MemWrite : in STD_LOGIC;
           ALUResIn : in STD_LOGIC_VECTOR (31 downto 0);
           RD2 : in STD_LOGIC_VECTOR (31 downto 0);
           CLK : in STD_LOGIC;
           EN : in STD_LOGIC;
           MemData : out STD_LOGIC_VECTOR (31 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR (31 downto 0));
end MEM;

architecture Behavioral of MEM is
type t_mem is array(0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
signal memorie :t_mem := (X"00000000",
X"00000000",X"00000000",X"00000000",
                            X"00000001",
                            X"00000002",
                            X"00000003",
                            X"00000004",
                            X"00000005",
                            X"00000006",
                            others=> X"00000000");

begin

process(CLK)
begin
if rising_edge(CLK) then
    if MemWrite='1' then
        memorie(conv_integer(ALUResIn(7 downto 2))) <= RD2;
    end if;
end if;
end process;

MemData<= memorie(conv_integer(ALUResIn(7 downto 2)));
ALUResOut <= ALUResIn;
end Behavioral;
