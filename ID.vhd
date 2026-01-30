
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ID is
  Port ( RegWrite: in std_logic;
        clk:in std_logic;
         Instr: in std_logic_Vector(25 downto 0);
         WA: in std_logic_vector(4 downto 0);
         En: in std_logic;
         ExtOp: in std_logic;
         WD:in std_logic_vector(31 downto 0);
         Rd1: out std_logic_vector(31 downto 0);
         Rd2: out std_logic_vector(31 downto 0);
        Ext_Imm: out std_logic_vector(31 downto 0);
        func: out std_logic_vector(5 downto 0);
        sa:out std_logic_vector(4 downto 0);
         rt : out std_logic_vector(4 downto 0);
         rd : out std_logic_vector(4 downto 0)
        
  );
end ID;

architecture Behavioral of ID is

component reg_file 
port(  clk : in std_logic;
    ra1 : in std_logic_vector(4 downto 0);
    ra2 : in std_logic_vector(4 downto 0);
    wa : in std_logic_vector(4 downto 0);
    wd : in std_logic_vector(31 downto 0);
    en:in std_logic;
    regwr : in std_logic;
    rd1 : out std_logic_vector(31 downto 0);
    rd2 : out std_logic_vector(31 downto 0));
   
end component;

signal ext:std_logic_vector(15 downto 0):=(others =>'0');

begin

rt<=Instr(20 downto 16);
rd<=Instr(15 downto 11);
func<=Instr(5 downto 0);
sa<=Instr(10 downto 6);
ext<=Instr(15 downto 0);

process(ext,ExtOp)
begin
    if ExtOp='0' then
        Ext_Imm<=X"0000"&ext;
    else
         Ext_Imm(31 downto 16)<=(others => ext(15));
         Ext_Imm(15 downto 0)<=ext;
    end if;

end process;


registru: reg_file port map(clk,Instr(25 downto 21),Instr(20 downto 16),WA,WD,en,RegWrite,Rd1,Rd2);

end Behavioral;
