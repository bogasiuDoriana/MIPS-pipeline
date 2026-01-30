
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_unsigned.all;


entity test_env is
  Port ( clk : in STD_LOGIC;
         btn : in STD_LOGIC_VECTOR (4 downto 0);
         sw : in STD_LOGIC_VECTOR (15 downto 0);
         led : out STD_LOGIC_VECTOR (9 downto 0);
         an : out STD_LOGIC_VECTOR (3 downto 0);
         cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is

signal en : std_logic;

signal outMuxSSD : std_logic_vector (31 downto 0);
signal outMux : std_logic_vector (31 downto 0);
signal instr : std_logic_vector (31 downto 0);
signal PC_4 : std_logic_vector (31 downto 0);
signal RegDest : std_logic :='0';
signal ExtOp : std_logic :='0';
signal RD1: std_logic_vector (31 downto 0);
signal RD2 : std_logic_vector (31 downto 0);
signal Ext_Imm : std_logic_vector (31 downto 0);
signal sa : std_logic_vector (4 downto 0);
signal ALURes : std_logic_vector (31 downto 0);
signal BranchAddress : std_logic_vector (31 downto 0);
signal Zero : std_logic :='0';
signal AluResOut : std_logic_vector (31 downto 0);
signal MemData : std_logic_vector (31 downto 0);
signal ALUSrc : std_logic :='0';
signal Branch : std_logic :='0';
signal Br_gtz : std_logic :='0';
signal Jump : std_logic :='0';
signal ALuOp : std_logic_vector(1 downto 0);
signal MemWrite : std_logic :='0';
signal MemtoReg : std_logic :='0';
signal RegWrite : std_logic :='0';
signal PcSrcIntrare :std_logic;
signal func :std_logic_vector(5 downto 0);
signal rt : std_logic_vector(4 downto 0):="00000";
signal rd : std_logic_vector(4 downto 0):="00000";
signal wa : std_logic_vector(4 downto 0);


signal instr_IF_ID : std_logic_vector(31 downto 0);
signal pc_4_IF_ID : std_logic_vector(31 downto 0);

signal rd1_ID_EX :std_logic_vector(31 downto 0);
signal rd2_ID_EX :std_logic_vector(31 downto 0);
signal extImm_ID_EX :std_logic_vector(31 downto 0);
signal func_ID_EX :std_logic_vector(5 downto 0);
signal sa_ID_EX :std_logic_vector(4 downto 0);
signal rt_ID_EX :std_logic_vector(4 downto 0):="00000";
signal rd_ID_EX :std_logic_vector(4 downto 0):="00000";
signal pc_4_ID_EX :std_logic_vector(31 downto 0);
signal regDest_ID_EX :std_logic;
signal ALUSrc_ID_EX :std_logic;
signal branch_ID_EX :std_logic;
signal memWrite_ID_EX :std_logic;
signal memtoReg_ID_EX :std_logic;
signal RegWrite_ID_EX :std_logic;
signal ALUOp_ID_EX :std_logic_vector(1 downto 0);


signal branch_EX_MEM: std_logic;
signal memWrite_EX_MEM: std_logic;
signal memToReg_EX_MEM: std_logic;
signal regWrite_EX_MEM: std_logic;
signal zero_EX_MEM: std_logic;
signal branchAddress_EX_MEM: std_logic_vector(31 downto 0);
signal ALURes_EX_MEM: std_logic_vector(31 downto 0);
signal WA_EX_MEM: std_logic_vector(4 downto 0);
signal rd2_EX_MEM: std_logic_vector(31 downto 0);


signal memToReg_MEM_WB: std_logic;
signal regWrite_MEM_WB: std_logic;
signal ALURes_MEM_WB: std_logic_vector(31 downto 0);
signal memData_MEM_WB: std_logic_vector(31 downto 0);
signal WA_MEM_WB: std_logic_vector(4 downto 0);

component MPG is  
Port ( enable : out STD_LOGIC;
           btn : in STD_LOGIC;
           clk : in STD_LOGIC);
end component;

component SSD is 
Port ( digits: in std_logic_vector (31 downto 0);
       clk: in std_logic;
       an: out std_logic_vector( 3 downto 0);
        cat: out std_logic_vector (6 downto 0));
end component;


component IFetch is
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
        
end component;

component ID is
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
end component;

component EX is 
    Port ( RD1 : in STD_LOGIC_VECTOR (31 downto 0);
           ALUSrc : in STD_LOGIC;
           RD2 : in STD_LOGIC_VECTOR (31 downto 0);
           Ext_Imm : in STD_LOGIC_VECTOR (31 downto 0);
           sa : in STD_LOGIC_VECTOR (4 downto 0);
           func : in STD_LOGIC_VECTOR (5 downto 0);
           ALUOp : in STD_LOGIC_VECTOR (1 downto 0);
           Pc_4 : in STD_LOGIC_VECTOR (31 downto 0);
           regDst: in std_logic;
           GTZ : out STD_LOGIC;
           Zero : out STD_LOGIC;
           ALURes : out STD_LOGIC_VECTOR (31 downto 0);
           BranchAddress : out STD_LOGIC_VECTOR (31 downto 0);
           rWa: out std_logic_vector(4 downto 0);
           rt: in std_logic_vector(4 downto 0);
           rd: in std_logic_vector(4 downto 0));
end component;

component MEM is
      Port ( MemWrite : in STD_LOGIC;
           ALUResIn : in STD_LOGIC_VECTOR (31 downto 0);
           RD2 : in STD_LOGIC_VECTOR (31 downto 0);
           CLK : in STD_LOGIC;
           EN : in STD_LOGIC;
           MemData : out STD_LOGIC_VECTOR (31 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR (31 downto 0));
end component;

component UC is
     Port ( Instr:in std_logic_vector(5 downto 0);
         RegDest:out std_logic;
         ExtOp: out std_logic;
         ALUSrc: out std_logic;
         Branch: out std_logic;
         Br_gtz: out std_logic;
         Jump: out std_logic;
         ALUOp: out std_logic_vector(1 downto 0);
         MemWrite: out std_logic;
         MemtoReg: out std_logic;
         RegWrite: out std_logic );
end component;

signal JumpAddress: std_logic_vector(31 downto 0) :=(others=>'0');
signal gtz: std_logic;
signal outSSD: std_logic_vector(15 downto 0);
begin

pcSrcIntrare<=branch_EX_MEM and Zero_EX_MEM;
JumpAddress<=PC_4_IF_ID(31 downto 28) & (Instr_IF_ID(25 downto 0) & "00");

mpgComponent: MPG port map(en, btn(0),clk);
iFetchComponent: IFetch
    port map (
        Jump => Jump,
        PCSrc => PcSrcIntrare,
        JumpAddress => JumpAddress,
        BranchAddress => BranchAddress_EX_MEM,
        Instruction => instr,
        Pc_4 => PC_4,
        Clk => clk,
        En => en,
        Rst => btn(1)
    );
ssdComponent: SSD port map(outMuxSSD,clk, an, cat);
IDComponent: ID port map(RegWrite_MEM_WB, clk, instr_IF_ID(25 downto 0), wa_MEM_WB, en, ExtOp, outMux, RD1, RD2, Ext_Imm, func, sa,rt,rd);
EXCopmponent: Ex port map(RD1_ID_EX, ALUSrc_ID_EX, RD2_ID_EX, extImm_ID_EX, sa_ID_EX, func_ID_EX, ALUOp_ID_EX, PC_4_ID_EX,regDest_ID_EX, gtz, Zero, ALURes, BranchAddress,wa,rt_ID_EX,rd_ID_EX);
MEMComponent: MEM port map(MemWrite_EX_MEM, ALURes_EX_MEM, RD2_EX_MEM, clk, en, MemData, ALUResOut);
UCComponent: UC port map(instr_IF_ID(31 downto 26), RegDest, ExtOp, ALUSrc, Branch, BR_gtz, Jump, ALUOp, MemWrite, MemtoReg, RegWrite);


process( instr, PC_4,RD1_ID_EX,RD2_ID_EX,ExtImm_ID_EX, ALURes,MemData,outMux,sw(7 downto 5))
begin
    case sw(7 downto 5) is
        when "000" => outMuxSSD  ( 15 downto 0) <= RD1_ID_EX ( 15 downto 0);
        when "001" => outMuxSSD ( 15 downto 0) <= RD2_ID_EX  ( 15 downto 0);
        when "010" => outMuxSSD ( 15 downto 0) <= ExtImm_ID_EX  ( 15 downto 0);
        when "011" => outMuxSSD ( 15 downto 0) <= ALURes  ( 15 downto 0);
        when others => outMuxSSD ( 15 downto 0) <= (others => '0');
     end case;
end process;

process(AluRes_MEM_WB, MemData_MEM_WB,MemtoReg_MEM_WB)
begin
    if MemtoReg_MEM_WB='0' then
            outMux<=ALURes_MEM_WB;
    else outMux<=MemData_MEM_WB;
    end if;
end process;


rf_IF_ID: process(clk)
begin
    if rising_edge(clk) then
    if en = '1' then
        if pcSrcIntrare = '1' then
            instr_IF_ID <= (others => '0'); -- NOP
            pc_4_IF_ID  <= (others => '0');
        else
            instr_IF_ID <= instr;
            pc_4_IF_ID  <= pc_4;
        end if;
    end if;
end if;

end process;


rf_ID_EX: process(clk)
begin
    if rising_edge(clk) then
    if en = '1' then
        if pcSrcIntrare = '1' then
            -- transforma in NOOP
            regDest_ID_EX  <= '0';
            ALUSrc_ID_EX   <= '0';
            branch_ID_EX   <= '0';
            memWrite_ID_EX <= '0';
            memtoReg_ID_EX <= '0';
            RegWrite_ID_EX <= '0';
            ALUOp_ID_EX    <= "00";
        else
            rd1_ID_EX <= rd1;
            rd2_ID_EX <= rd2;
            extImm_ID_EX <= ext_imm;
            func_ID_EX <= func;
            sa_ID_EX <= sa;
            rt_ID_EX <= rt;
            rd_ID_EX <= rd;
            pc_4_ID_EX <= pc_4_IF_ID;
            regDest_ID_EX <= regDest;
            ALUSrc_ID_EX <= ALUSrc;
            branch_ID_EX <= branch;
            memWrite_ID_EX <= memWrite;
            memtoReg_ID_EX <= memToReg;
            RegWrite_ID_EX <= RegWrite;
            ALUOp_ID_EX <= ALUOp;
        end if;
    end if;
end if;

end process;



rf_EX_MEM:process(clk)
begin
    if rising_edge(clk) then
        if en='1' then 
        Branch_EX_MEM <= Branch_ID_EX;
        MemWrite_EX_MEM <= MemWrite_ID_EX;
        MemToReg_EX_MEM <= MemToReg_ID_EX;
        regWrite_EX_MEM <=  RegWrite_ID_EX;
        Zero_EX_MEM <= zero;
        branchAddress_EX_MEM <= BranchAddress;
        ALURes_EX_MEM <= ALURes;
        WA_EX_MEM <= wa;
        RD2_EX_MEM <= RD2_ID_EX;
        end if;
    end if;
end process;


rf_MEM_WB:process(clk)
begin
    if rising_edge(clk) then
      if en='1' then 
         MemToReg_MEM_WB <= MemToReg_EX_MEM;
         RegWrite_MEM_WB <= RegWrite_EX_MEM;
         ALURES_MEM_WB <= ALUResOut;
         MemData_MEM_WB <=MemData;
         WA_MEM_WB <= WA_EX_MEM;
      end if;
    end if;
end process;

led(9 downto 0) <= ALUOp & RegDest & ExtOp & ALUSrc & Branch & Jump & MemWrite & MemToReg & RegWrite;

end Behavioral;