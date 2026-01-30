library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IFetch is
  Port ( 
        Jump : in STD_LOGIC;
           PCSrc : in STD_LOGIC;
           JumpAddress : in STD_LOGIC_VECTOR(31 downto 0);
          BranchAddress : in STD_LOGIC_VECTOR(31 downto 0);
          Instruction: out STD_LOGIC_VECTOR(31 downto 0);
          Pc_4 : out STD_LOGIC_VECTOR(31 downto 0);
           Clk : in STD_LOGIC;
            En : in STD_LOGIC;
           Rst : in STD_LOGIC);
end IFetch;

architecture Behavioral of IFetch is
type t_mem is array(0 to 31) of STD_LOGIC_VECTOR(31 downto 0);

--Programul face suma elementelor pare dintr-un vector de 6 elemente.
--Vectorul este stocat in memorie incepand cu adresa 16, iar elementelui lui sunt stocate consecutiv
--Rezultatul este stocat in memorie la adresa 0

signal instrMem: t_mem:=(   b"001000_00000_00001_0000000000010000",  --  X"20010010"  00: addi  $1, $0 16 primu nr la adresa 16            
b"001000_00000_00010_0000000000000110",  --  X"20020006"  01: addi  $2, $0 6   cate nr avem  
b"001000_00000_00111_0000000000000001",  --  X"20070001"  02: addi  $7, $0 1  pt a verifica ca i par        
b"000000_00011_00011_00011_00000_100110",  -- X"631826"  03: xor  $3, $3,$3     $3 va fi contorul
b"000000_00100_00100_00100_00000_100110",  --  X"842026" 04: xor  $4, $4,$4     $4 suma la inceput=0
b"001000_00000_00000_0000000000000000",	 --X"20000000" 05 NoOp : addi  $0, $0 0				  
b"000100_00010_00011_0000000000010010",   --  X"10430012"  06: beq $2,$3, 18    sarim 18 instr daca contorul are destule numere
b"001000_00000_00000_0000000000000000",	 --X"20000000" 07 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 08 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 09 NoOp : addi  $0, $0 0	
b"100011_00001_00101_0000000000000000",   -- X"8C250000"  10: lw  $5, 0($1)   $5 valoarea elementului curent
b"001000_00000_00000_0000000000000000",	 --X"20000000" 11 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 12 NoOp : addi  $0, $0 0	
b"001100_00101_00110_0000000000000001",  --  X"20A60001"  13: andi    $6, $5, 1   test�m cel mai putin semnificativ bit pentru a verifica dac� num�rul este par
b"001000_00000_00000_0000000000000000",	 --X"20000000" 14 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 15 NoOp : addi  $0, $0 0	
b"000100_00110_00111_0000000000000100",  --  X"10C70004" 16: beq $6, $7, 4   sarim 4 instr ca sa nu adunam la suma daca este impar
b"001000_00000_00000_0000000000000000",	 --X"20000000" 17 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 18 NoOp : addi  $0, $0 0	
b"001000_00000_00000_0000000000000000",	 --X"20000000" 19 NoOp : addi  $0, $0 0	
b"000000_00100_00101_00100_00000_100000",  --  X"852020"  20: add  $4, $4,$5   adunam la suma
b"001000_00001_00001_0000000000000100", --  X"20210004" 21: addi    $1, $1, 4   incrementam cu 4 adresa ca sa trecem la urm element
b"001000_00011_00011_0000000000000001", --  X"20630001" 22: addi $3,$3, 1  incrementam contorul pt nr de elemente
b"000010_00000000000000000000000110",   --  X"8000006"  23: j 6  sare inapoi la instr 6
b"001000_00000_00000_0000000000000000",	 --X"20000000" 24 NoOp : addi  $0, $0 0	
b"101011_00000_00100_0000000000000000", --  X"AC040000" 25: sw $4, 0($0)  stocam rezultatul in memorie la adresa 0
        others=>X"00000000");

signal pc_out:std_logic_vector(31 downto 0):=(others=>'0');
signal sum_out:std_logic_vector(31 downto 0):=(others=>'0');
signal mux1_out:std_logic_vector(31 downto 0):=(others=>'0');
signal mux2_out:std_logic_vector(31 downto 0):=(others=>'0');


begin
-- PC
    process(clk, en, rst)
    begin
        if rst = '1' then
            pc_out <= x"00000000";
        else
            if rising_edge(clk) then
                if en = '1' then
                    pc_out <= mux2_out;
                end if;
            end if;
        end if;
    end process;
    
    -- sumator 
    sum_out <= pc_out + 4;
    
    -- memoria de instructiuni
    Instruction <= instrMem(to_integer(unsigned(pc_out(6 downto 2))));
    
    pc_4 <= sum_out;
    
    -- mux1
    mux1_out <= sum_out when PCSrc = '0'
                else BranchAddress;
    
    -- mux2
    mux2_out <= mux1_out when jump = '0'
                else JumpAddress;
    

end Behavioral;
