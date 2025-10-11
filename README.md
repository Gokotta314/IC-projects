# Digital-LMS-algorithm-calibration-for-SARADC
Successive approximation register SAR ADCs are commonly adopted because of their simple structure and low power consumption. However, it is quite difficult to design a high-speed SAR ADC with a resolution of more than 10 bits due to unavoidable capacitor mismatch problem in capacitive DACs. In order to address the capacitor mismatch problem, this work designed a 12-bit 25 Ms/s SAR ADC in 40 nm CMOS. VCM-based CDAC and Rotating\&averaging technique are employed to calibrate capacitor mismatch, without increasing the area of capacitors, by simply using different combinations of capacitor groups for four conversions of the same input signal and averaging the results. Simulation of random mismatch with a standard deviation of 1\% demonstrates that the error can be reduced from $2.5×10^{-3}$ mV(\~10 LSB) to $1×10^{-3}$ mV(\~4 LSB), and the INL is improved from 5 LSB to 1.5 LSB. LMS algorithm is utilised to perform the digital calibration, whereby the mismatch error is computed based on the average of the results of the four conversions to extract the real bit-weights. Simulation indicates that calibration convergence is achieved within 20,000 samples, which can further reduce the error to $5×10^{-4}$ mV(~2 LSB), and the INL is shown to improve to 0.5 LSB. Moreover, it is possible to terminate rotation\&averaging process once the calibration has been completed, thus enhancing sampling rate up to 80 Ms/s, which effectively solves the issue of low conversion rate that is typically caused by the rotation and averaging technique.

$E = mc^2$

$$
\int x^2 dx = \frac{x^3}{3} + C
$$


逐次逼近寄存器SAR ADC结构简单、功耗低，因此被普遍采用。然而，由于电容DAC中不可避免的电容失配问题，要设计出分辨率超过10位的高速SAR ADC相当困难。本文使用40 nm COMS工艺设计了一款12位25 Ms/s SAR ADC。针对电容失配问题，采用VCM-based CDAC，利用旋转平均技术对电容失配进行校正，在不增加电容面积的情况下，采用不同电容组合对同一输入信号进行四次转换并求平均值。对标准差为1\%的随机失配仿真，结果显示可以将误差由范围从$2.5×10^{-3}$ mV（约10 LSB）降至从$1×10^{-3}$ mV（约4 LSB），INL由5 LSB改善为1.5 LSB。配合LMS算法进行数字校准，基于四次转换结果的平均值计算误差，求解真实的电容权重，仿真显示LMS算法在20000次转换内完成收敛，可以进一步将误差降低至$5×10^{-4}$ mV（约2 LSB），INL改善为0.5 LSB。并且，在完成校准后可停止旋转平均操作，从而使采样率达到80 Ms/s，解决了旋转平均技术导致转换率低的问题。

最小均方LMS（Least Mean Squares）算法是一种基于梯度下降法的自适应滤波算法,通过最小化误差平方均值来优化系数。LMS算法的目的是通过迭代逐步调整滤波器系数使输出结果与期望输出之间的误差逐步减小。本项目主要参考文献Digital_Background-Calibration_Algorithm_for_Split_ADC_Architecture进行LMS校准。

针对本项目研究的12位SAR ADC电容失配误差问题，最终输出结果为电容权重$W_i$与数字输出$d_i$按位相乘的结果，即：![公式](https://latex.codecogs.com/svg.latex?\Large&space;result=\sum_{i=0}^{11}W_i\cdot d_i)。由于电容失配的影响，实际电容权重偏离理想电容权重，此时如果仍然使用理想电容权重计算输出结果，输出结果相对理想输出$result_{ideal}$会存在一个偏差，即：
![公式](https://latex.codecogs.com/svg.latex?\Large&space;result=result_{ideal}+error)
![公式](https://latex.codecogs.com/svg.latex?\Large&space;result=\sum_{i=0}^{11}W_i\cdot d_i)
该偏差error实际上是由用于计算的电容权重与实际电容权重之间的偏差导致的，用$\epsilon_i$表示电容权重误差$(W_i-W_{i_{real}})$,则输出结果为：
$$
result=result_{ideal}+\sum_{i=0}^{11}\epsilon_id_i
$$
重点关注尝试误差的这一部分：
\begin{equation}
error=\sum_{i=0}^{11}\epsilon_id_i
\end{equation}

如果将计算转换结果时产生误差的过程视为一个滤波器，则数字输出$d_i$为滤波器的输入信号，电容权重误差$\epsilon_i$为滤波器系数，转换结果误差error为滤波器的实际输出。本项目校准的目标是尽可能减小误差，所以滤波器的期望输出为零。

因此，本项目针对转换结果误差error进行最小化均方误差校准，调整用于计算输出的电容权重，使$\epsilon_i$减小，可以使输出结果result尽可能接近理想输出$result_{ideal}$。

其基本思想可以总结为以下几个步骤：

1.使用当前（第n次迭代时）电容权重系数$W(n)$对数字输出$d(n)$进行转换，得到ADC的输出信号$result(n)={W(n)}^T\cdot d(n)$。

其中$W(n)=[W_0(n),W_1(n),W_2(n),...,W_{11}(n)]$，$d(n)={[d_0(n),d_1(n),d_2(n),...,d_{11}(n)]}^T$。

计算ADC的输出$result(n)$相对于理想输出$result_{ideal}(n)$的误差$error(n)$：
\begin{equation}
error(n)=result(n)-result_{ideal}(n)
\end{equation}

2.经过N次转换后，得到矩阵:
\begin{equation}
\begin{bmatrix} error(1)\\error(2)\\error(3)\\...\\error(N)\end{bmatrix}
=\begin{bmatrix}d_0(1)&d_1(1)&d_2(1)&...&d_{11}(1)\\d_0(2)&d_1(2)&d_2(2)&...&d_{11}(2)\\d_0(3)&d_1(3)&d_2(3)&...&d_{11}(3)\\...&...&...&...&...\\d_0(N)&d_1(N)&d_2(N)&...&d_{11}(N)\end{bmatrix}×\begin{bmatrix}\epsilon_0\\\epsilon_1\\\epsilon_2\\...\\\epsilon_{11}\end{bmatrix}
\label{矩阵}
\end{equation}

其中$d_i(N)$为第N次转换中模拟板块DAC的数字输出，error为第N次转换的转换结果误差，二者均为已知量，所以可以通过矩阵求逆得到$\epsilon_i$的值。

3.基于矩阵求逆得到的$\epsilon_i$的值，采用梯度下降法更新权重系数W。因为$\epsilon_i$表示电容权重误差$(W_i-W_{i_{real}})$，所以为了使电容权重接近实际电容权重，每N次转换后：
\begin{equation}
    W_i(n+1)=W_i(n)-\mu_w\epsilon_i\quad(\textit{n为N的倍数})
    \label{权重更新公式}
\end{equation}
其中，$\mu_w$为步长参数，控制算法收敛速度与稳定性之间的平衡。

该算法基于理想输出校准，在实际应用中可以选择伪理想值作为校准的基础。可以通过分离式ADC或混洗方案得到对于同一输入信号的不同转换结果，将同一输入信号不同转换结果的平均值视作理想输出值，作为迭代校准的基础信息。如果两个ADC都正确校准，则两个输出将一致，即二者之差Δx将为零，在Δx不为零的情况下，两个转换的差用于后台校正算法生成校正系数。后台持续更新电容权重系数存入一个校正LUT，用于校正数字输出。

对于本项目所采用的旋转平均算法，四组电容轮流负责MSB、MSB-1和其余位，因此每一次转换中的电容权重信息是互相关联的，比如第二次转换中的MSB-1电容同时也是第一次转换中的其他位电容并联的结果，所以当第一次转换的实际电容权重的估计值更新后，第二次转换中的MSB-1电容也可以进行一次迭代。

经过以上分析，采用旋转平均算法相比于分离式ADC方案有以下优势：

1.电容阵列分为四组进行旋转，重复使用，不需要引入额外的电容，节省了面积；

2.每次转换只改变DAC内部电容阵列的连接关系，共用除DAC以外的部分，不需要考虑offset和gain对计算的影响；

3.四次转换的电容是对电容阵列的不同组合，电容之间互相关联，相比于分离式有更多信息，可利用电容间的关系提高大电容校准系数的迭代频率。

之前提到的计算涉及矩阵求逆操作，在FPGA中实现矩阵求逆需要消耗大量的资源，而LMS算法的迭代过程不需要矩阵求逆的精确解。因此本项目采用矩阵求逆的近似解方法（下文中将用e表示$\epsilon$的近似解），将LMS迭代应用于误差估计。下面将对矩阵求逆的简化计算方法进行介绍。

以一个简单的线性方程组$A\cdot B=C$为例，已知矩阵A和C的值，求解B：
\begin{equation}
\begin{bmatrix}a_{11}&a_{12}&a_{13}\\a_{21}&a_{22}&a_{23}\\a_{31}&a_{32}&a_{33}\end{bmatrix}×\begin{bmatrix}b_1\\b_2\\b_3\end{bmatrix}=\begin{bmatrix}c_1\\c_2\\c_3\end{bmatrix}
\end{equation}

展开式中第一行的矩阵乘积，
\begin{equation}
a_{11}b_1+a_{12}b_2+a_{13}b_3=c_1
\end{equation}

如果已知$b_2$和$b_3$，就可以求解$b_1$。本文采用迭代方式，利用之前的值更新求解：
\begin{equation}
b_1^{(new)}=\frac{1}{a_{11}}(c_1-a_{12}b_2^{(old)}-a_{13}b_3^{(old)})
\end{equation}

同理，对于矩阵的其他行也可以推导出类似的表达式，得到：
\begin{equation}
\begin{bmatrix}b_1^{(new)}\\b_2^{(new)}\\b_3^{(new)}\end{bmatrix}=\begin{bmatrix}\frac{1}{a_{11}}&0&0\\0&\frac{1}{a_{22}}&0\\0&0&\frac{1}{a_{33}}\end{bmatrix}×\Biggl(\begin{bmatrix}c_1\\c_2\\c_3\end{bmatrix}-\begin{bmatrix}0&\frac{1}{a_{12}}&\frac{1}{a_{13}}\\\frac{1}{a_{21}}&0&\frac{1}{a_{23}}\\\frac{1}{a_{31}}&\frac{1}{a_{32}}&0\end{bmatrix}\begin{bmatrix}b_1^{(old)}\\b_2^{(old)}\\b_3^{(old)}\end{bmatrix}\Biggr)
\end{equation}

因此，对于\cref{矩阵}，矩阵求逆近似解为：
\begin{equation}
\begin{bmatrix}e_0^{(new)}\\e_1^{(new)}\\...\\e_{11}^{(new)}\end{bmatrix}=\begin{bmatrix}\frac{1}{d_{0}(1)}&0&...&0\\0&\frac{1}{d_{1}(2)}&...&0\\0&0&...&\frac{1}{d_{11}(N)}\end{bmatrix}×\Biggl(\begin{bmatrix}error(1)\\error(2)\\...\\error(N)\end{bmatrix}-\begin{bmatrix}0&\frac{1}{d_{1}(1)}&...&\frac{1}{d_{11}(1)}\\\frac{1}{d_{0}(2)}&0&...&\frac{1}{d_{11}(2)}\\...，，&...&...&...\\\frac{1}{d_{0}(N)}&\frac{1}{d_{1}(N)}&\frac{1}{d_{10}(N)}&0\end{bmatrix}\begin{bmatrix}e_0^{(old)}\\e_1^{(old)}\\...\\e_{11}^{(old)}\end{bmatrix}\Biggr)
\label{矩阵求逆公式}
\end{equation}

理论上$N\ge12$时可解出e的值，为避免矩阵的奇异性，通常需要$N>>12$，本文采用引入伪随机数的方法避免奇异性。

在迭代过程中，为保证稳定性，上式中的解仅作为修正值$e_m$，用于更新权重误差近似值e：
\begin{equation}
    e(n+1)=(1-\mu_ee(n))+\mu_ee_{m}\quad(\textit{n为N的倍数})
\end{equation}

并用权重误差近似值e更新权重W：
\begin{equation}
    W(n+1)=W(n)-\mu_we(n+1)\quad(\textit{n为N的倍数})
\end{equation}

在校准的初始化阶段，设置权重W为理想值，设置权重误差的近似解e为0。$\mu_e$和$\mu_w$为步长参数，控制算法收敛速度与稳定性之间的平衡，一般将其大小设置为$\frac{1}{2\textit{的幂次方}}$。由于$d_i$的值只可能为1或-1，该方法的计算和迭代只涉及加减法和移位操作，相比于直接矩阵求逆，占用的资源大大减少。

由于本项目中LMS算法以旋转平均的结果为伪理想值，实际上是使四次转换结果向它们的平均值靠近，因此存在一个问题：当旋转操作的四次转换结果多次向同一方向偏离实际结果时，转换结果的平均值也会偏离实际结果，此时平均值已经不适合作为为理想值，后续迭代中所有转换结果都会偏离实际结果。在这种情况下，算法得到的是局部最优解，而非我们需要的全局最优解。
为避免出现局部最优的情况，需要在\cref{权重更新公式}的基础上引入伪随机数rand：

\begin{equation}
    W_i(n+1)=W_i(n)-\mu_w\epsilon_i+rand\quad(\textit{n为N的倍数})
\end{equation}

伪随机数可能为正也可能为负，防止所有结果向同一方向偏移。

另外，当样本容量太少或是当变量间存在完全相关性时会出现奇异矩阵，因此一般需要收集多次（远大于N次）转换结果用于计算。引入伪随机数也可以增加样本多样性，避免奇异性。

matlab仿真与验证
在matlab中对DAC进行建模，模拟SAR ADC的转换过程，采用不同的电容组合对同一输入信号进行四次转换，其中,设置电容阵列存在1\%的误差。根据公式对权重误差修正量$e_ m$、权重误差e和权重W进行迭代。之后，根据误差e对权重w进行迭代。

由于采用旋转平均技术，四次转换使用的电容互相关联，可利用该信息进行额外的迭代。为了避免出现局部最优问题，在用误差e对权重w进行迭代时，加入伪随机数。

这段代码对无校准、采用旋转平均技术、采用旋转平均技术和LMS算法、采用旋转平均技术和LMS算法并加入伪随机数等方案进行仿真，对比误差和线性度参数，下面将展示仿真结果。
在无校准的情况下，对于随机输入，输出结果的误差如图所示，最大误差约为$2.5×10^{-3}$ mV。

<img width="466" height="366" alt="无校准error" src="https://github.com/user-attachments/assets/971a2787-0d8f-4078-bcfc-bd6649c8936e" />

无校准情况下的DNL和INL如图所示。

<img width="446" height="354" alt="无校准DNL" src="https://github.com/user-attachments/assets/2099aeca-2f5c-4151-a2b9-c119e4e3b477" />
<img width="451" height="357" alt="无校准INL" src="https://github.com/user-attachments/assets/7fc81d53-4e45-4e88-b91a-cae1d10db17c" />

采用旋转平均技术，对于随机输入，进行四次转换并取平均作为输出结果，输出结果误差如图所示，最大误差降为$7×10^{-4}$ mV。

<img width="462" height="368" alt="旋转平均error" src="https://github.com/user-attachments/assets/0e81dccc-34a6-4b9e-89a1-0ccd085ac224" />

采用旋转平均技术后的DNL和INL如图所示，均减小至原本的一半以下。

<img width="450" height="350" alt="旋转平均DNL" src="https://github.com/user-attachments/assets/f9033b4b-b19b-465d-b183-76217ae3cbbe" />
<img width="457" height="350" alt="旋转平均INL" src="https://github.com/user-attachments/assets/745a6539-ba3f-41eb-a51b-b8de73d82cb2" />

在旋转平均技术的基础上，用LMS算法对权重进行校准，对于随机输入，以四次转换的平均作为理想值进行校准，用校准后的权重计算输出结果，误差如图所示。

<img width="332" height="780" alt="LMSerror" src="https://github.com/user-attachments/assets/f5eb1fad-730f-4d4b-8f20-1f25e6f2a204" />

LMS算法对电容权重进行校准，可以在20000次转换内完成收敛，仿真结果显示，在一段时间内四组转换结果与理想值的误差均逐渐减小。

但是在20000次迭代后反而会出现误差逐渐增大的情况，出现这种现象的原因是，LMS算法中将四次平均的结果作为伪理想值，对电容权重进行校准，使四次转换结果接近平均值，但是当四次转换结果同时偏离真正的理想值时，平均的结果也会偏离，如图所示，即出现局部最优的情况。

<img width="446" height="385" alt="LMSpravgerror" src="https://github.com/user-attachments/assets/cb8c7ea4-1fad-4d7e-b8c3-d3eddc6ec42c" />

在LMS算法对权重迭代时加入伪随机数干扰，使结果向不同的方向偏离，避免局部最优，使误差进一步减小。对于随机输入，用校准后的权重计算输出结果，误差如图所示，最大误差进一步降为$4×10^{-4}$ mV。

<img width="334" height="734" alt="LMSprerror" src="https://github.com/user-attachments/assets/9431561f-7418-4ac7-bf5f-eb1881ad5aee" />


校准后DNL和INL如图所示，DNL改善为1 LSB，INL改善为0.5 LSB。

<img width="453" height="352" alt="LMSDNL" src="https://github.com/user-attachments/assets/0d0edcde-c30c-40d4-ad46-02812faa2682" />
<img width="452" height="352" alt="LMSINL" src="https://github.com/user-attachments/assets/42460516-2630-4b40-9469-abf7bf927388" />

通过仿真，可以确定LMS算法中的相关参数，设置迭代参数$\mu_e = \frac{1}{32}$，$\mu_w = \frac{1}{1024}$，伪随机数在$- \frac{1}{1024}$到$\frac{1}{1024}$之间比较合适。

LMS算法在20000次转换（耗时约1ms）内完成收敛，可以将误差范围从$2.5×10^{-3}$ mV（约10 LSB）降至$4×10^{-4}$ mV（约2 LSB），接近量化误差。

数字模块基于LMS算法实现动态误差估计与权重校准。

定义寄存器数组e1$\sim$e4和em1$\sim$em4均为24位有符号数数组，用于储存误差估计值和误差修正值。定义寄存器数组w1$\sim$w4均为28位数组，用于储存权重值。定义寄存器result1$\sim$result4均为32位有符号数，用于储存四次转换结果。

复位时所有误差寄存器e1$\sim$e4和em1$\sim$em4清零，权重寄存器w1$\sim$w4初始化为理论值w\_ideal（如 w\_ideal[0] = 28'h800\_0000，w\_ideal[1] = 28'h400\_0000）。

信号M[0]$\sim$M[3]表示四次转换的完成情况，根据信号M[3:0]读取输入信号$d_i$，依次输入四通道并行处理，根据权重值$w1\sim w4$计算得到result1$\sim$result4，由于$d_i$为1或-1，计算只涉及加减法。M=4'b1111时，四次转换完成，计算result1$\sim$result4的平均值result\_avg，涉及加法和移位操作。

在并行处理模块中采用状态机分时控制误差更新与权重调整流程，确保时序收敛与资源高效复用。

定义状态：IDLE（2’b00）、UPDATE\_EM（2’b01）、UPDATE\_E（2’b10）、COMPUTE（2’b11）。由于是并行操作，下文中将用e、em和w表示e1$\sim$e4、em1$\sim$em4和w1$\sim$w4。

状态转换示意图如图所示。

<img width="154" height="305" alt="状态转换示意图" src="https://github.com/user-attachments/assets/f051ddeb-0feb-4b24-a429-2cf23a2ca500" />

空闲状态IDLE：初始化计数器cnt=0，等待LMS模块使能信号en激活。若使能信号en有效，且M=4'b0001，代表第一次转换完成，进入UPDATE\_EM状态，否则保持IDLE状态。

误差修正值更新状态UPDATE\_EM：若en=0，返回IDLE状态；若en=1，且M=4'b1111，代表对这次采样的输入信号的四次转换全部完成，将update\_em赋值为1，进行一次误差修正值更新（通过迭代完成矩阵求逆操作），并进入UPDATE\_E状态，否则保持UPDATE\_EM状态。

误差估计值更新状态UPDATE\_E：若en=0，返回IDLE状态；若en=1，且M=4'b0000，代表新的一次采样开始，计数器cnt进行一次计数。若cnt=N\_bit-1，代表一次矩阵求逆操作完成，将update\_e赋值为1，进行一次误差估计值更新，并进入COMPUTE状态，否则返回UPDATE\_EM状态继续进行矩阵求逆操作。

权重值更新状态COMPUTE：若en=0，返回IDLE状态；若en=1，将compute赋值为1，进行权重多轮迭代，由cnt\_w计数，当cnt\_w=2’b10时，代表多轮迭代完成，返回UPDATE\_EM状态进行新一次矩阵求逆操作，否则保持COMPUTE状态。

